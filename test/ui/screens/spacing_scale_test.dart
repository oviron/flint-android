import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Screens space things by the Iskra scale (IskraSpace, IskraSize), so a step
// changes in one place. A number written into a padding, a spacer (a SizedBox
// with no child) or a gap is a step off the scale; one that is not spacing
// gets a name that says what it is. Zero is not a step.
//
// The editor screens are not on the scale yet.

/// [source] with comments and the insides of strings blanked out, lines
/// kept, so what is left is code.
String codeOnly(String source) {
  final out = StringBuffer();
  var i = 0;
  void blank(int end) {
    for (; i < end && i < source.length; i++) {
      out.write(source[i] == '\n' ? '\n' : ' ');
    }
  }

  while (i < source.length) {
    if (source.startsWith('//', i)) {
      final end = source.indexOf('\n', i);
      blank(end < 0 ? source.length : end);
    } else if (source.startsWith('/*', i)) {
      final end = source.indexOf('*/', i + 2);
      blank(end < 0 ? source.length : end + 2);
    } else if (source[i] == "'" || source[i] == '"') {
      final quote = source.startsWith(source[i] * 3, i)
          ? source[i] * 3
          : source[i];
      final raw = i > 0 && source[i - 1] == 'r';
      var j = i + quote.length;
      while (j < source.length && !source.startsWith(quote, j)) {
        j += !raw && source[j] == r'\' ? 2 : 1;
      }
      blank(j + quote.length);
    } else {
      out.write(source[i++]);
    }
  }
  return out.toString();
}

/// The end of the argument list that opens at [open], just after a `(`.
int _close(String code, int open) {
  var depth = 1;
  var i = open;
  while (depth > 0) {
    final char = code[i++];
    if ('([{'.contains(char)) depth++;
    if (')]}'.contains(char)) depth--;
  }
  return i - 1;
}

/// The top-level, comma-separated arguments of `code[start, end)`.
List<(int, String)> _arguments(String code, int start, int end) {
  final found = <(int, String)>[];
  var depth = 0;
  var from = start;
  for (var i = start; i <= end; i++) {
    final char = i == end ? ',' : code[i];
    if ('([{'.contains(char)) depth++;
    if (')]}'.contains(char)) depth--;
    if (char == ',' && depth == 0) {
      found.add((from, code.substring(from, i)));
      from = i + 1;
    }
  }
  return [
    for (final (at, text) in found)
      if (text.trim().isNotEmpty) (at, text),
  ];
}

final _number = RegExp(r'(?<![\w.])(\d+(?:\.\d+)?)(?![\w.])');
final _construct = RegExp(
  r'\bEdgeInsets(?:Directional)?\.\w+\(|\bSizedBox\(|\b(?:spacing|runSpacing):',
);

/// The raw spacing numbers in [source], as `line: number`.
List<String> rawSpacing(String source) {
  final code = codeOnly(source);
  final spans = <(int, String)>[];
  for (final match in _construct.allMatches(code)) {
    final text = match[0]!;
    if (text.startsWith('EdgeInsets')) {
      spans.add((
        match.end,
        code.substring(match.end, _close(code, match.end)),
      ));
    } else if (text == 'SizedBox(') {
      final args = _arguments(code, match.end, _close(code, match.end));
      if (args.any((arg) => arg.$2.trim().startsWith('child:'))) continue;
      spans.addAll(
        args.where((arg) => RegExp(r'^\s*(height|width):').hasMatch(arg.$2)),
      );
    } else {
      // A gap: up to the end of its argument.
      var depth = 0;
      var i = match.end;
      for (; i < code.length; i++) {
        final char = code[i];
        if ('([{'.contains(char)) depth++;
        if (')]}'.contains(char)) {
          if (depth == 0) break;
          depth--;
        }
        if (char == ',' && depth == 0) break;
      }
      spans.add((match.end, code.substring(match.end, i)));
    }
  }
  int lineOf(int offset) =>
      '\n'.allMatches(code.substring(0, offset)).length + 1;
  return [
    for (final (at, text) in spans)
      for (final number in _number.allMatches(text))
        if (double.parse(number[1]!) != 0)
          '${lineOf(at + number.start)}: ${number[1]}',
  ];
}

void main() {
  test('the check finds a raw step in each kind of spacing', () {
    expect(
      rawSpacing('''
const EdgeInsets.fromLTRB(IskraSpace.s1, 0, 6, 0);
SizedBox(height: 4);
Row(spacing: IskraSpace.s3 + 2);
SizedBox(width: 240, child: x);
Wrap(runSpacing: IskraSpace.s2);
SizedBox(
  height: 4,
);
SizedBox(width: 8, height: IskraSpace.s3);
'''),
      ['1: 6', '2: 4', '3: 2', '7: 4', '9: 8'],
    );
  });

  test('the check reads code, not comments or strings', () {
    expect(
      rawSpacing(r"""
// SizedBox(height: 4)
/* EdgeInsets.all(8) */
Text('spacing: 12');
Text("EdgeInsets.all(${x})");
Text(r'SizedBox(width: 2)');
Text('''
Row(spacing: 6)
''');
SizedBox(height: IskraSpace.s1);
"""),
      isEmpty,
    );
  });

  test('screens space by the Iskra scale', () {
    final offenders = <String>[];
    final files = Directory('lib/ui/screens')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => !file.path.contains('/editor/'));
    for (final file in files) {
      for (final hit in rawSpacing(file.readAsStringSync())) {
        offenders.add('${file.path}:$hit');
      }
    }
    expect(offenders, isEmpty);
  });
}
