import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show FontLoader;
import 'package:flutter_test/flutter_test.dart';

import 'iskra_host.dart';

/// Every page title the app bar carries, by its key in `arb/`.
const _pageTitles = [
  'diagnostics',
  'edAApps',
  'edARules',
  'edBGlobalRules',
  'edBGroupsTitle',
  'edBListTitle',
  'edBMoreTitle',
  'edBNewList',
  'edBNewNode',
  'edBNodesTitle',
  'edBOverride',
  'networkRulesTitle',
  'profile',
  'resourceUsageTitle',
  'setAbout',
  'setAdvanced',
  'setAppearance',
  'setBackup',
  'setBehavior',
  'setCore',
  'setCoreVersion',
  'setDeveloper',
  'setDns',
  'setDnsKeys',
  'setDnsMore',
  'setGeodata',
  'setLogging',
  'setScripts',
  'setSniffer',
  'setSnifferMore',
  'setTile',
  'setTunnel',
  'setWorkMode',
  'srvProviders',
];

/// The titles of the tab roots.
const _rootTitles = ['homeAppTitle', 'setTitle', 'tabServers'];

Map<String, String> _strings(String locale) =>
    (json.decode(File('arb/intl_$locale.arb').readAsStringSync()) as Map)
        .cast<String, Object?>()
        .map((k, v) => MapEntry(k, '$v'));

void main() {
  // The test font draws every glyph a full em wide; titles are measured in
  // the app's own fonts.
  setUpAll(() async {
    for (final (family, file) in const [
      (IskraFonts.display, 'Unbounded-Variable.ttf'),
      (IskraFonts.body, 'Inter-Variable.ttf'),
    ]) {
      await (FontLoader(family)..addFont(
            File(
              'assets/fonts/$file',
            ).readAsBytes().then((b) => ByteData.sublistView(b)),
          ))
          .load();
    }
  });

  for (final locale in const ['en', 'ru']) {
    testWidgets('page titles in «$locale» are read whole at 360 dp and '
        'text x1.3', (tester) async {
      tester.view.physicalSize = const Size(360, 3200);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final strings = _strings(locale);
      final titles = [
        for (final key in _pageTitles) (strings[key]!, false),
        for (final key in _rootTitles) (strings[key]!, true),
      ];
      // A page of a profile names it under the title, as «Правила для всех
      // профилей» in the profile editor does.
      final subtitle = strings['edBForThisProfile']!.replaceAll(
        '{profile}',
        'Mobile',
      );
      await tester.pumpWidget(
        iskraHost(
          SingleChildScrollView(
            child: Column(
              children: [
                for (final (title, root) in titles)
                  for (final sub in [null, if (!root) subtitle])
                    IskraAppBar(
                      title: title,
                      subtitle: sub,
                      root: root,
                      showBack: !root,
                      // A settings page's ⋮ «Сбросить».
                      actions: [
                        IskraIconButton(
                          icon: IskraIcons.more,
                          tooltip: 'More',
                          onPressed: () {},
                        ),
                      ],
                    ),
              ],
            ),
          ),
        ),
      );
      expect(find.text(strings['edBGlobalRules']!), findsNWidgets(2));
      for (final (title, _) in titles) {
        for (final element in find.text(title).evaluate()) {
          final paragraph = element.renderObject! as RenderParagraph;
          expect(paragraph.didExceedMaxLines, isFalse, reason: title);
        }
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a title that does not fit on one line steps down and wraps; '
      'one that fits keeps the bar\'s size', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const long = 'Правила для всех профилей';
    await tester.pumpWidget(
      iskraHost(
        const Column(
          children: [
            IskraAppBar(title: long, showBack: true),
            IskraAppBar(title: 'DNS', showBack: true),
            IskraAppBar(title: long, subtitle: 'Mobile.yaml', showBack: true),
          ],
        ),
      ),
    );
    final texts = tester.widgetList<Text>(find.text(long)).toList();
    expect(texts.first.maxLines, 2);
    expect(texts.first.style!.fontSize, IskraType.titleS.fontSize);
    final dns = tester.widget<Text>(find.text('DNS'));
    expect(dns.maxLines, 1);
    expect(dns.style!.fontSize, IskraType.title.fontSize);
    // Under a subtitle it is still read whole, the bar as high as before.
    final paragraph = tester.renderObject<RenderParagraph>(
      find.text(long).last,
    );
    expect(paragraph.didExceedMaxLines, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long subtitle is one cut line and does not step a short '
      'title down', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final subtitle = List.filled(8, 'A very long profile name').join(' ');
    await tester.pumpWidget(
      iskraHost(IskraAppBar(title: 'DNS', subtitle: subtitle, showBack: true)),
    );
    final dns = tester.widget<Text>(find.text('DNS'));
    expect(dns.style!.fontSize, IskraType.title.fontSize);
    expect(dns.textScaler!.scale(1), 1.3);
    expect(tester.widget<Text>(find.text(subtitle)).maxLines, 1);
    expect(tester.takeException(), isNull);
  });
}
