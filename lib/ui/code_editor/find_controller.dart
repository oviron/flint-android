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

  // A search a later one or a close made stale is dropped.
  int _generation = 0;
  bool _capped = false;
  bool _expanding = false;
  CodeLines? _seenLines;
  String? _searchedText;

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
    final result = v.result;
    return _big && (result == null || result.option != v.option);
  }

  bool get _big => _code.codeLines.lineCount > bigDocumentLines;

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
    if (result != null && !result.dirty && result.option == v.option) {
      nextMatch();
    } else {
      _search();
    }
  }

  @override
  List<CodeLineSelection>? get allMatchSelections {
    final result = value?.result;
    if (result == null || result.dirty) return null;
    return [
      for (final match in result.matches) ?convertMatchToSelection(match),
    ];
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

  @override
  void toggleRegex() => _setOption((o) => o.copyWith(regex: !o.regex));

  @override
  void toggleCaseSensitive() =>
      _setOption((o) => o.copyWith(caseSensitive: !o.caseSensitive));

  void _setOption(CodeFindOption Function(CodeFindOption) change) {
    final v = value;
    if (v == null) return;
    value = v.copyWith(option: change(v.option), result: null);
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
    final regExp = v?.option.regExp;
    if (v == null || regExp == null || v.option.pattern.isEmpty) return;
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
    value = v.copyWith(
      option: v.option.copyWith(pattern: findInputController.text),
      result: null,
    );
    if (!_big) _search();
  }

  void _onCode() {
    final lines = _code.codeLines;
    if (_expanding || identical(lines, _seenLines)) return;
    _seenLines = lines;
    final v = value;
    final result = v?.result;
    if (v == null || result == null) return;
    // A fold or an unfold changes the lines, not the text.
    if (lines.asString(TextLineBreak.lf) == _searchedText) return;
    if (_big) {
      // The matches no longer fit the text: Enter searches again.
      value = v.copyWith(result: result.copyWith(dirty: true));
    } else {
      _search();
    }
  }

  Future<void> _search() async {
    final v = value;
    if (v == null) return;
    final generation = ++_generation;
    final option = v.option;
    if (option.pattern.isEmpty || option.regExp == null) {
      value = v.copyWith(result: null, searching: false);
      return;
    }
    final lines = _code.codeLines;
    final text = lines.asString(TextLineBreak.lf);
    final query = (
      text: text,
      pattern: option.pattern,
      caseSensitive: option.caseSensitive,
      regex: option.regex,
    );
    final ({Int32List matches, bool capped}) found;
    if (lines.lineCount > bigDocumentLines) {
      value = v.copyWith(result: null, searching: true);
      found = await compute(findMatches, query);
      if (generation != _generation) return;
    } else {
      found = findMatches(query);
    }
    final now = value;
    if (now == null || now.option != option) return;
    _seenLines = lines;
    _searchedText = text;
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

/// The matches of a search in [query]'s text, each as its start line and
/// offset and end line and offset, in one pass; at most [maxFindMatches].
@visibleForTesting
({Int32List matches, bool capped}) findMatches(
  ({String text, String pattern, bool caseSensitive, bool regex}) query,
) {
  final regExp = RegExp(
    query.regex ? query.pattern : RegExp.escape(query.pattern),
    caseSensitive: query.caseSensitive,
  );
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
  for (final match in regExp.allMatches(text)) {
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
