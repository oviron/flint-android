import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:re_editor/re_editor.dart';

/// Past this many lines a search runs on Enter only, away from the UI thread.
const bigDocumentLines = 5000;

/// The most matches a search counts and highlights.
const maxFindMatches = 10000;

/// The search of [IskraCodeEditor] in place of re_editor's own, which maps
/// each match to its line from the top and so takes minutes on a profile of
/// tens of thousands of lines. One pass over the text here, at most
/// [maxFindMatches] matches. A small document is searched as the pattern is
/// typed; a big one when it is submitted ([submit]), in an isolate.
class IskraFindController extends ValueNotifier<CodeFindValue?>
    implements CodeFindController {
  final CodeLineEditingController _code;

  @override
  final findInputController = TextEditingController();
  @override
  final replaceInputController = TextEditingController();
  @override
  final findInputFocusNode = FocusNode();
  @override
  final replaceInputFocusNode = FocusNode();

  // A search a later one, an edit or a close made stale is dropped.
  int _generation = 0;
  // Goes up with each change of the lines but the unfolding a match asks
  // for: an edit, or a fold, which a big document searches again for too.
  int _revision = 0;
  CodeLines? _seenLines;
  bool _expanding = false;
  bool _capped = false;
  // The query and lines the last finished search was for, matches or none.
  ({CodeFindOption option, int revision})? _done;
  // The matches as on screen, for one fold layout.
  CodeLines? _layout;
  List<CodeLineSelection>? _layoutMatches;
  List<CodeLineSelection>? _highlights;
  CodeLines? _sizedLines;
  bool _bigLines = false;

  IskraFindController(this._code) : super(null) {
    _code.addListener(_onCode);
    findInputController.addListener(_onPattern);
  }

  /// Whether the matches stop at [maxFindMatches].
  bool get capped => _capped;

  /// Whether the pattern waits for [submit]: a big document, not searched
  /// for it yet.
  bool get awaitsSubmit {
    final v = value;
    if (v == null || v.option.pattern.isEmpty || v.searching) return false;
    return _big && !_searched(v.option);
  }

  bool get _big {
    final lines = _code.codeLines;
    if (!identical(lines, _sizedLines)) {
      _sizedLines = lines;
      _bigLines = lines.lineCount > bigDocumentLines;
    }
    return _bigLines;
  }

  bool _searched(CodeFindOption option) =>
      _done == (option: option, revision: _revision);

  @override
  void dispose() {
    _generation++;
    _code.removeListener(_onCode);
    findInputController.removeListener(_onPattern);
    findInputController.dispose();
    replaceInputController.dispose();
    findInputFocusNode.dispose();
    replaceInputFocusNode.dispose();
    super.dispose();
  }

  /// Enter in the field: the next match, or the search itself if the
  /// matches are not of this pattern and text.
  void submit() {
    final v = value;
    final result = v?.result;
    if (v == null) return;
    if (result != null && !result.dirty && _searched(v.option)) {
      nextMatch();
    } else {
      _search();
    }
  }

  @override
  List<CodeLineSelection>? get allMatchSelections {
    final result = value?.result;
    if (result == null || result.dirty) return null;
    final layout = _code.codeLines;
    if (!identical(layout, _layout) ||
        !identical(result.matches, _layoutMatches)) {
      _layout = layout;
      _layoutMatches = result.matches;
      _highlights = visibleMatches(layout.toList(), result.matches);
    }
    return _highlights;
  }

  @override
  CodeLineSelection? get currentMatchSelection {
    final result = value?.result;
    final match = result?.currentMatch;
    if (match == null || result!.dirty) return null;
    return convertMatchToSelection(match);
  }

  @override
  void findMode() => _open(replace: false);

  @override
  void replaceMode() => _open(replace: true);

  void _open({required bool replace}) {
    (replace ? replaceInputFocusNode : findInputFocusNode).requestFocus();
    final selection = _code.selection;
    final filled = selection.isCollapsed || !selection.isSameLine
        ? null
        : _code.selectedText;
    findInputController.removeListener(_onPattern);
    findInputController.value = filled == null
        ? findInputController.value.copyWith(
            selection: TextSelection(
              baseOffset: 0,
              extentOffset: findInputController.text.length,
            ),
          )
        : TextEditingValue(
            text: filled,
            selection: TextSelection(
              baseOffset: 0,
              extentOffset: filled.length,
            ),
          );
    findInputController.addListener(_onPattern);
    final v = value ?? const CodeFindValue.empty();
    value = v.copyWith(
      option: v.option.copyWith(pattern: findInputController.text),
      replaceMode: replace,
      result: null,
    );
    // Opening is asked for: the text it starts with is searched, big or not.
    _search();
  }

  @override
  void focusOnFindInput() {
    findInputFocusNode.requestFocus();
    findInputController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: findInputController.text.length,
    );
  }

  @override
  void focusOnReplaceInput() {
    replaceInputFocusNode.requestFocus();
    replaceInputController.selection = TextSelection(
      baseOffset: 0,
      extentOffset: replaceInputController.text.length,
    );
  }

  @override
  void toggleMode() {
    final v = value;
    if (v == null) return;
    value = v.copyWith(replaceMode: !v.replaceMode, result: v.result);
  }

  @override
  void close() {
    _generation++;
    value = null;
  }

  // The query or the text changed: what is running is for neither.
  void _cancel() {
    _generation++;
    final v = value;
    if (v != null && v.searching) {
      value = v.copyWith(result: v.result, searching: false);
    }
  }

  @override
  void toggleRegex() => _setOption((o) => o.copyWith(regex: !o.regex));

  @override
  void toggleCaseSensitive() =>
      _setOption((o) => o.copyWith(caseSensitive: !o.caseSensitive));

  void _setOption(CodeFindOption Function(CodeFindOption) change) {
    final v = value;
    if (v == null) return;
    _cancel();
    value = v.copyWith(
      option: change(v.option),
      result: null,
      searching: false,
    );
    _search();
  }

  @override
  void previousMatch() => _step((result) => result.previous);

  @override
  void nextMatch() => _step((result) => result.next);

  void _step(CodeFindResult Function(CodeFindResult) to) {
    final v = value;
    final result = v?.result;
    if (v == null || result == null || result.dirty) return;
    final next = v.copyWith(result: to(result));
    _expandTo(next.result?.currentMatch);
    value = next;
    if (result.matches.length == 1) {
      final selection = currentMatchSelection;
      if (selection != null) {
        _code.makePositionCenterIfInvisible(selection.start);
      }
    }
  }

  @override
  void replaceMatch() {
    final result = value?.result;
    if (result == null || result.dirty) return;
    _expandTo(result.currentMatch);
    final selection = currentMatchSelection;
    if (selection == null) return;
    _code.replaceSelection(replaceInputController.text, selection);
    _search();
  }

  @override
  void replaceAllMatches() {
    final v = value;
    if (v == null || v.option.pattern.isEmpty) return;
    final regExp = findRegExp(v.option);
    if (regExp == null) return;
    _code.replaceAll(regExp, replaceInputController.text);
    _search();
  }

  @override
  CodeLineSelection? convertMatchToSelection(CodeLineSelection match) {
    final base = _code.lineIndex2Index(match.baseIndex);
    // In a folded chunk: not on screen.
    if (base.chunkIndex >= 0) return null;
    final extent = match.isSameLine
        ? base
        : _code.lineIndex2Index(match.extentIndex);
    if (extent.chunkIndex >= 0) return null;
    return match.copyWith(baseIndex: base.index, extentIndex: extent.index);
  }

  void _onPattern() {
    final v = value;
    if (v == null || findInputController.text == v.option.pattern) return;
    _cancel();
    value = v.copyWith(
      option: v.option.copyWith(pattern: findInputController.text),
      result: null,
      searching: false,
    );
    if (!_big) _search();
  }

  void _onCode() {
    final lines = _code.codeLines;
    if (identical(lines, _seenLines)) return;
    _seenLines = lines;
    if (_expanding) return;
    _revision++;
    final v = value;
    if (v == null || v.option.pattern.isEmpty) return;
    _cancel();
    if (_big) {
      // The matches no longer fit the text: Enter searches again.
      final now = value!;
      value = now.copyWith(result: now.result?.copyWith(dirty: true));
    } else {
      _search();
    }
  }

  void _search() {
    final v = value;
    if (v == null) return;
    final generation = ++_generation;
    final revision = _revision;
    final option = v.option;
    if (option.pattern.isEmpty || findRegExp(option) == null) {
      _done = (option: option, revision: revision);
      value = v.copyWith(result: null, searching: false);
      return;
    }
    final lines = _code.codeLines;
    final query = (text: lines.asString(TextLineBreak.lf), option: option);
    if (!_big) {
      _apply(findMatches(query), option, lines, revision);
      return;
    }
    value = v.copyWith(result: null, searching: true);
    unawaited(
      compute(findMatches, query).then(
        (found) {
          if (generation == _generation && revision == _revision) {
            _apply(found, option, lines, revision);
          }
        },
        onError: (Object _) {
          final now = value;
          if (generation == _generation && now != null) {
            value = now.copyWith(result: null, searching: false);
          }
        },
      ),
    );
  }

  void _apply(
    ({Int32List matches, bool capped}) found,
    CodeFindOption option,
    CodeLines lines,
    int revision,
  ) {
    final now = value;
    if (now == null || now.option != option) return;
    _done = (option: option, revision: revision);
    _capped = found.capped;
    final result = _result(found.matches, option, lines);
    final next = now.copyWith(result: result, searching: false);
    _expandTo(result?.currentMatch);
    value = next;
  }

  CodeFindResult? _result(
    Int32List flat,
    CodeFindOption option,
    CodeLines lines,
  ) {
    if (flat.isEmpty) return null;
    final matches = [
      for (var i = 0; i < flat.length; i += 4)
        CodeLineSelection(
          baseIndex: flat[i],
          baseOffset: flat[i + 1],
          extentIndex: flat[i + 2],
          extentOffset: flat[i + 3],
        ),
    ];
    // The first match at or after the cursor, as re_editor picks it.
    final at = _code.unfoldLineSelection;
    var index = matches.length - 1;
    for (; index > 0; index--) {
      final m = matches[index];
      if (m.contains(at) ||
          m.endIndex < at.startIndex ||
          (m.endIndex == at.startIndex && m.endOffset <= at.startOffset)) {
        break;
      }
    }
    return CodeFindResult(
      index: max(index, 0),
      matches: matches,
      option: option,
      codeLines: lines,
      dirty: false,
    );
  }

  // A match in a folded chunk unfolds it, the outer chunks first.
  void _expandTo(CodeLineSelection? match) {
    if (match == null) return;
    _expanding = true;
    try {
      while (true) {
        final start = _code.lineIndex2Index(match.startIndex);
        final end = _code.lineIndex2Index(match.endIndex);
        if (start.chunkIndex >= 0) {
          _code.expandChunk(start.index);
        } else if (end.chunkIndex >= 0) {
          _code.expandChunk(end.index);
        } else {
          break;
        }
      }
    } finally {
      _expanding = false;
      _seenLines = _code.codeLines;
    }
  }
}

/// The search of [option], as re_editor builds it but over Unicode code
/// points; null for a pattern that is not a regular expression.
RegExp? findRegExp(CodeFindOption option) {
  try {
    return RegExp(
      option.regex ? option.pattern : RegExp.escape(option.pattern),
      caseSensitive: option.caseSensitive,
      unicode: true,
    );
  } on FormatException {
    return null;
  }
}

/// The matches of a search in [query]'s text, each as its start line and
/// offset and end line and offset, in one pass; at most [maxFindMatches].
@visibleForTesting
({Int32List matches, bool capped}) findMatches(
  ({String text, CodeFindOption option}) query,
) {
  final regExp = findRegExp(query.option);
  final text = query.text;
  final out = <int>[];
  var line = 0;
  var lineStart = 0;
  var scanned = 0;
  // Offsets only grow: the line of each is found from the last one's.
  (int, int) position(int offset) {
    for (; scanned < offset; scanned++) {
      if (text.codeUnitAt(scanned) == 0x0A) {
        line++;
        lineStart = scanned + 1;
      }
    }
    return (line, offset - lineStart);
  }

  var count = 0;
  var capped = false;
  final Iterable<Match> matches = regExp == null
      ? const []
      : regExp.allMatches(text);
  for (final match in matches) {
    if (count == maxFindMatches) {
      capped = true;
      break;
    }
    final (startLine, startOffset) = position(match.start);
    final (endLine, endOffset) = position(match.end);
    out.addAll([startLine, startOffset, endLine, endOffset]);
    count++;
  }
  return (matches: Int32List.fromList(out), capped: capped);
}

/// [matches], in the lines of the whole text and in order, as they are on
/// screen in [lines], whose folded chunks hold lines of their own; a match
/// in a folded chunk is left out. One pass over both.
@visibleForTesting
List<CodeLineSelection> visibleMatches(
  List<CodeLine> lines,
  List<CodeLineSelection> matches,
) {
  var row = 0;
  var first = 0;
  var span = lines.isEmpty ? 0 : lines[0].lineCount;
  // Lines only grow from match to match, base to extent.
  int? visible(int line) {
    while (row < lines.length && first + span <= line) {
      first += span;
      row++;
      if (row < lines.length) span = lines[row].lineCount;
    }
    return row < lines.length && line == first ? row : null;
  }

  return [
    for (final match in matches)
      if ((visible(match.startIndex), visible(match.endIndex)) case (
        final int base,
        final int extent,
      ))
        match.copyWith(baseIndex: base, extentIndex: extent),
  ];
}
