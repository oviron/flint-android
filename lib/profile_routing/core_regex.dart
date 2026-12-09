/// Whether the core compiles [filter], a `filter` or `exclude-filter` of a
/// group or a subscription: expressions split by backticks. Its regexes are
/// not Dart's nor Go's RE2 but regexp2's, the .NET kind: lookarounds and
/// `(?i)` are fine, and a bad one of a group ends the core with a panic.
bool isCoreFilter(String filter) => filter.split('`').every(isCoreRegex);

/// Whether regexp2 (v1.12, no options) compiles [pattern]. Follows its
/// parser.
bool isCoreRegex(String pattern) {
  try {
    _Scanner(pattern).scan();
    return true;
  } on FormatException {
    return false;
  }
}

const _bad = FormatException('bad regex');

final _wordChar = RegExp(
  r'^[\p{L}\p{Mn}\p{Nd}\p{Pc}\u200C\u200D]$',
  unicode: true,
);

class _Scanner {
  final List<String> _chars;
  int _at = 0;

  // `(?x)`: whitespace and `#` comments mean nothing. Lasts to the end of
  // its group, so the value outside is kept for each open one.
  bool _spaced = false;
  final _open = <bool>[];

  // Groups, and what refers to them: checked at the end, as a reference may
  // come before its group.
  int _unnamed = 0;
  final _names = <String>{};
  final _numbers = <int>{};
  final _nameRefs = <String>{};
  final _numberRefs = <int>{};

  _Scanner(String pattern)
    : _chars = [for (final r in pattern.runes) String.fromCharCode(r)];

  bool get _end => _at >= _chars.length;

  String? _peek([int ahead = 0]) =>
      _at + ahead < _chars.length ? _chars[_at + ahead] : null;

  String _next() => _end ? throw _bad : _chars[_at++];

  bool _take(String text) {
    for (var i = 0; i < text.length; i++) {
      if (_peek(i) != text[i]) return false;
    }
    _at += text.length;
    return true;
  }

  static bool _isWord(String? c) => c != null && _wordChar.hasMatch(c);

  static bool _isDigit(String? c) =>
      c != null && c.compareTo('0') >= 0 && c.compareTo('9') <= 0;

  int _decimal() {
    var value = 0;
    while (_isDigit(_peek())) {
      value = value * 10 + int.parse(_next());
      if (value > 0x7fffffff) throw _bad;
    }
    return value;
  }

  String _word() {
    final start = _at;
    while (_isWord(_peek())) {
      _at++;
    }
    return _chars.sublist(start, _at).join();
  }

  void scan() {
    // Whether a quantifier may come next.
    var unit = false;
    while (true) {
      _skipBlank();
      if (_end) break;
      if (_quantifier()) {
        if (!unit) throw _bad;
        unit = false;
        continue;
      }
      switch (_next()) {
        case '(':
          _open.add(_spaced);
          if (!_openGroup()) _open.removeLast();
          unit = false;
        case ')':
          if (_open.isEmpty) throw _bad;
          _spaced = _open.removeLast();
          unit = true;
        case '|':
          unit = false;
        case '[':
          _charClass();
          unit = true;
        case r'\':
          _escape();
          unit = true;
        default:
          unit = true;
      }
    }
    if (_open.isNotEmpty) throw _bad;
    _checkReferences();
  }

  // Comments, `(?#…)`, and what `(?x)` leaves out.
  void _skipBlank() {
    while (true) {
      if (_take('(?#')) {
        while (_next() != ')') {}
      } else if (_spaced && ' \t\n\f\r'.contains(_peek() ?? 'x')) {
        _at++;
      } else if (_spaced && _peek() == '#') {
        while (!_end && _peek() != '\n') {
          _at++;
        }
      } else {
        return;
      }
    }
  }

  // `*`, `+`, `?`, `{n}`, `{n,}` or `{n,m}`, with a `?` that makes it lazy;
  // any other brace is a plain character.
  bool _quantifier() {
    final start = _at;
    if (_take('{')) {
      if (!_isDigit(_peek())) {
        _at = start;
        return false;
      }
      final from = _at;
      while (_isDigit(_peek())) {
        _at++;
      }
      final open = _take(',');
      while (open && _isDigit(_peek())) {
        _at++;
      }
      if (!_take('}')) {
        _at = start;
        return false;
      }
      _at = from;
      final min = _decimal();
      _take(',');
      final max = _isDigit(_peek()) ? _decimal() : null;
      _take('}');
      if (max != null && min > max) throw _bad;
    } else if (!_take('*') && !_take('+') && !_take('?')) {
      return false;
    }
    _skipBlank();
    _take('?');
    return true;
  }

  // After `(`; false when it only set options, `(?i)`.
  bool _openGroup() {
    if (_peek() != '?' || _peek(1) == ')') {
      _unnamed++;
      return true;
    }
    _at++;
    for (final kind in const [':', '=', '!', '>', '<=', '<!']) {
      if (_take(kind)) return true;
    }
    if (_take("'")) return _groupName("'");
    if (_take('<')) return _groupName('>');
    // A condition, `(?(…)yes|no)`: read as a group inside this one.
    if (_peek() == '(') return true;
    var on = true;
    while (!_end) {
      final c = _peek()!;
      if (c == '-' || c == '+') {
        on = c == '+';
      } else if (!'imnsxduIMNSXDU'.contains(c)) {
        break;
      } else if (c == 'x' || c == 'X') {
        _spaced = on;
      }
      _at++;
    }
    if (_take(')')) return false;
    if (_take(':')) return true;
    throw _bad;
  }

  // `name`, `1`, or with a balancing part, `name-other`, `-other`.
  bool _groupName(String close) {
    if (_isDigit(_peek())) {
      final number = _decimal();
      if (number == 0) throw _bad;
      _numbers.add(number);
    } else if (_isWord(_peek())) {
      _names.add(_word());
    } else if (_peek() != '-') {
      throw _bad;
    }
    if (_take('-')) {
      if (_isDigit(_peek())) {
        _numberRefs.add(_decimal());
      } else if (_isWord(_peek())) {
        _nameRefs.add(_word());
      } else {
        throw _bad;
      }
    }
    if (!_take(close)) throw _bad;
    return true;
  }

  // After `\`, outside a class.
  void _escape() {
    if (_end) throw _bad;
    final c = _peek()!;
    if ('bBAGZzwWsSdD'.contains(c)) {
      _at++;
    } else if (c == 'p' || c == 'P') {
      _at++;
      _property();
    } else if (c == 'k') {
      _at++;
      final open = _next();
      final close = switch (open) {
        '<' => '>',
        "'" => "'",
        _ => throw _bad,
      };
      _reference(close);
    } else if (_isDigit(c) && c != '0') {
      final start = _at;
      final number = _decimal();
      if (number <= 9) {
        _numberRefs.add(number);
      } else if (number > _unnamedAhead) {
        // No such group: an octal code, then plain digits.
        _at = start;
        _charEscape();
      }
    } else {
      _charEscape();
    }
  }

  // Every `(` there is: more digits than that are not a reference.
  int get _unnamedAhead => _chars.where((c) => c == '(').length;

  void _reference(String close) {
    if (_isDigit(_peek())) {
      _numberRefs.add(_decimal());
    } else {
      final name = _word();
      if (name.isEmpty) throw _bad;
      _nameRefs.add(name);
    }
    if (!_take(close)) throw _bad;
  }

  // After `\p`: `{Name}` or one letter.
  void _property() {
    final String name;
    if (_take('{')) {
      final start = _at;
      while (_isWord(_peek()) || _peek() == '-') {
        _at++;
      }
      name = _chars.sublist(start, _at).join();
      if (!_take('}')) throw _bad;
    } else {
      name = _next();
    }
    if (!RegExp(r'^\w+$').hasMatch(name)) throw _bad;
    for (final p in [name, if (name.length > 2) 'Script=$name']) {
      try {
        RegExp('\\p{$p}', unicode: true);
        return;
      } on FormatException {
        continue;
      }
    }
    throw _bad;
  }

  // After `\`: the code of the character it stands for.
  int _charEscape() {
    final c = _next();
    if ('01234567'.contains(c)) {
      var value = int.parse(c);
      for (var i = 0; i < 2 && '01234567'.contains(_peek() ?? 'x'); i++) {
        value = value * 8 + int.parse(_next());
      }
      return value & 0xff;
    }
    switch (c) {
      case 'x':
        if (!_take('{')) return _hex(2);
        final start = _at;
        while (_peek() != null && _peek() != '}') {
          _at++;
        }
        final digits = _chars.sublist(start, _at).join();
        if (!_take('}')) throw _bad;
        final value = RegExp(r'^[0-9A-Fa-f]+$').hasMatch(digits)
            ? int.tryParse(digits, radix: 16)
            : null;
        if (value == null || value > 0x10ffff) throw _bad;
        return value;
      case 'u':
        return _hex(4);
      case 'a':
        return 7;
      case 'b':
        return 8;
      case 'e':
        return 0x1b;
      case 'f':
        return 0xc;
      case 'n':
        return 0xa;
      case 'r':
        return 0xd;
      case 't':
        return 9;
      case 'v':
        return 0xb;
      case 'c':
        final code = _next().toUpperCase().runes.first - 0x40;
        if (code < 0 || code >= 0x20) throw _bad;
        return code;
    }
    if (_isWord(c)) throw _bad;
    return c.runes.first;
  }

  int _hex(int length) {
    var digits = '';
    for (var i = 0; i < length; i++) {
      digits += _next();
    }
    if (!RegExp(r'^[0-9A-Fa-f]+$').hasMatch(digits)) throw _bad;
    return int.parse(digits, radix: 16);
  }

  // After `[`.
  void _charClass() {
    _take('^');
    var first = true;
    int? from;
    while (true) {
      final c = _next();
      var code = c.runes.first;
      var escaped = false;
      final atStart = first;
      first = false;
      if (c == ']' && !atStart) return;
      if (c == r'\' && !_end) {
        final e = _peek()!;
        if ('dDsSwWpP'.contains(e)) {
          _at++;
          if (from != null) throw _bad;
          if (e == 'p' || e == 'P') _property();
          continue;
        }
        if (_take('-')) continue;
        code = _charEscape();
        escaped = true;
      } else if (c == '[' && from == null && _peek() == ':') {
        // `[:alpha:]` is skipped.
        final start = _at++;
        if (_chars.length - _at > 1) _take('^');
        _word();
        if (!_take(':]')) _at = start;
      }
      if (from != null) {
        // `a-[` starts a subtraction, `[a-z-[aeiou]]`.
        if (c == '[' && !escaped && !atStart) {
          _subtraction();
        } else if (from > code) {
          throw _bad;
        }
        from = null;
      } else if (_peek() == '-' && _peek(1) != null && _peek(1) != ']') {
        from = code;
        _at++;
      } else if (c == '-' && !escaped && !atStart && _take('[')) {
        _subtraction();
      }
    }
  }

  void _subtraction() {
    _charClass();
    if (!_end && _peek() != ']') throw _bad;
  }

  void _checkReferences() {
    // Unnamed groups count from 1, named ones take the free numbers after.
    final slots = {0, for (var i = 1; i <= _unnamed; i++) i, ..._numbers};
    var slot = _unnamed + 1;
    for (var i = 0; i < _names.length; i++) {
      while (!slots.add(slot)) {
        slot++;
      }
    }
    final named = _names.containsAll(_nameRefs);
    if (!named || !slots.containsAll(_numberRefs)) throw _bad;
  }
}
