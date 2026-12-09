import 'package:flint/ui/code_editor/find_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:re_editor/re_editor.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('findMatches', () {
    ({String text, CodeFindOption option}) q(
      String text,
      String pattern, {
      bool regex = false,
      bool caseSensitive = false,
    }) => (
      text: text,
      option: CodeFindOption(
        pattern: pattern,
        caseSensitive: caseSensitive,
        regex: regex,
      ),
    );

    test('gives the line and offset of each end', () {
      final found = findMatches(q('ab\nxab\n\nab', 'ab'));
      expect(found.matches, [0, 0, 0, 2, 1, 1, 1, 3, 3, 0, 3, 2]);
      expect(found.capped, isFalse);
    });

    test('a match across lines ends on its own line', () {
      final found = findMatches(q('a\nb\nc', r'a\nb', regex: true));
      expect(found.matches, [0, 0, 1, 1]);
    });

    test('takes the case option', () {
      expect(findMatches(q('A a', 'a')).matches.length, 8);
      expect(findMatches(q('A a', 'a', caseSensitive: true)).matches, [
        0,
        2,
        0,
        3,
      ]);
    });

    test('steps over code points, not halves of them', () {
      expect(findMatches(q('😀a', '.', regex: true)).matches, [
        0, 0, 0, 2, //
        0, 2, 0, 3,
      ]);
    });

    test('stops at the cap on a big profile, the last one in place', () {
      final text = List.filled(40000, '  - name: a').join('\n');
      final found = findMatches(q(text, 'a'));
      expect(found.capped, isTrue);
      expect(found.matches.length, maxFindMatches * 4);
      // «a» of «name» and the value: two a line.
      final last = found.matches.length - 4;
      expect(found.matches[last], maxFindMatches ~/ 2 - 1);
      expect(found.matches[last + 1], '  - name: '.length);
    });
  });

  test('visibleMatches maps lines past folds and drops folded ones', () {
    // Line 0 folds lines 1 and 2; line 3 is on screen as row 1.
    final lines = [
      const CodeLine('a', [CodeLine('b'), CodeLine('c')]),
      const CodeLine('d'),
    ];
    CodeLineSelection at(int line) => CodeLineSelection(
      baseIndex: line,
      baseOffset: 0,
      extentIndex: line,
      extentOffset: 1,
    );
    expect(visibleMatches(lines, [at(0), at(2), at(3)]), [
      at(0),
      at(3).copyWith(baseIndex: 1, extentIndex: 1),
    ]);
  });

  group('the controller', () {
    late CodeLineEditingController code;
    late IskraFindController find;

    void open(String text) {
      code = CodeLineEditingController.fromText(text);
      find = IskraFindController(code)..findMode();
    }

    tearDown(() {
      find.dispose();
      code.dispose();
    });

    test('searches a small document as the pattern is typed', () {
      open('one\ntwo\none');
      find.findInputController.text = 'one';
      expect(find.value!.result!.matches.length, 2);
      expect(find.awaitsSubmit, isFalse);

      code.text = 'one\none\none';
      expect(find.value!.result!.matches.length, 3);
    });

    test('searches a big document on Enter only, off the UI thread', () async {
      final text = List.filled(bigDocumentLines + 1, 'proxy').join('\n');
      open(text);
      find.findInputController.text = 'pro';
      expect(find.value!.result, isNull);
      expect(find.value!.searching, isFalse);
      expect(find.awaitsSubmit, isTrue);

      find.submit();
      expect(find.value!.searching, isTrue);
      while (find.value!.searching) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(find.value!.result!.matches.length, bigDocumentLines + 1);
      expect(find.awaitsSubmit, isFalse);

      // Enter again steps on; an edit leaves the matches to search again.
      find.submit();
      expect(find.value!.result!.index, 1);
      code.text = '$text\nproxy';
      expect(find.value!.result!.dirty, isTrue);
    });

    Future<void> settle() async {
      for (var i = 0; i < 200 && find.value!.searching; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
    }

    String big() => List.filled(bigDocumentLines + 1, 'proxy').join('\n');

    test('an edit during a search drops its matches', () async {
      final text = big();
      open(text);
      find.findInputController.text = 'pro';
      find.submit();
      code.text = 'xx\n$text';
      expect(find.value!.searching, isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(find.value!.result, isNull);
      expect(find.awaitsSubmit, isTrue);
    });

    test('a new pattern during a search stops it', () async {
      open(big());
      find.findInputController.text = 'pro';
      find.submit();
      find.findInputController.text = 'prox';
      expect(find.value!.searching, isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(find.value!.result, isNull);
      expect(find.awaitsSubmit, isTrue);
    });

    test('a search with no matches is done, not waiting', () async {
      open(big());
      find.findInputController.text = 'nothing';
      find.submit();
      await settle();
      expect(find.value!.result, isNull);
      expect(find.awaitsSubmit, isFalse);
    });

    test('moving the cursor keeps the matches', () async {
      open(big());
      find.findInputController.text = 'pro';
      find.submit();
      await settle();
      code.selection = const CodeLineSelection.collapsed(index: 3, offset: 1);
      expect(find.value!.result!.dirty, isFalse);
      expect(find.allMatchSelections!.length, bigDocumentLines + 1);
    });
  });
}
