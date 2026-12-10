import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// Screens space things by the Iskra scale (IskraSpace, IskraSize), so a step
// changes in one place. A number written into a padding, a spacer or a gap is
// a step off the scale; one that is not spacing gets a name that says what it
// is. Zero is not a step.
//
// The editor screens are not on the scale yet.

final _construct = RegExp(
  r'EdgeInsets(?:Directional)?\.\w+\('
  r'|SizedBox\(\s*(?:height|width):\s*[^,()]+\)'
  r'|\b(?:spacing|runSpacing):\s*[^,\n)]+',
);
final _number = RegExp(r'(?<![\w.])(\d+(?:\.\d+)?)(?![\w.])');

/// The raw spacing numbers in [source], as `line: number`.
List<String> rawSpacing(String source) {
  final found = <String>[];
  for (final match in _construct.allMatches(source)) {
    final text = match[0]!;
    final int start;
    final int end;
    if (text.endsWith('(')) {
      start = match.end;
      var depth = 1;
      var i = start;
      while (depth > 0) {
        final char = source[i++];
        if (char == '(') depth++;
        if (char == ')') depth--;
      }
      end = i - 1;
    } else {
      start = match.start + text.indexOf(':') + 1;
      end = match.end;
    }
    for (final number in _number.allMatches(source.substring(start, end))) {
      if (double.parse(number[1]!) == 0) continue;
      final line = '\n'.allMatches(source.substring(0, start)).length + 1;
      found.add('$line: ${number[1]}');
    }
  }
  return found;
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
'''),
      ['1: 6', '2: 4', '3: 2'],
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
