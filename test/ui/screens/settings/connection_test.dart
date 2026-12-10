import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/screens/settings/dns.dart';
import 'package:flint/ui/screens/settings/tunnel.dart';
import 'package:flint/ui/screens/settings/work_mode.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'settings_host.dart';
import '../../finders.dart';

Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(TextField).first, text);
  await tester.tap(find.text('Save'));
  await tester.pumpAndSettle();
}

void main() {
  group('Work mode', () {
    testWidgets('VPN or port only is a segment on the page', (tester) async {
      final container = await pumpSettings(tester, const WorkModeView());
      expect(find.textContaining('127.0.0.1:7890'), findsOneWidget);
      await tester.tap(find.text('Port only'));
      await tester.pumpAndSettle();
      expect(container.read(vpnSettingProvider).enable, isFalse);
    });

    testWidgets('a port in the reserved range is refused, a free one saved', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const WorkModeView());
      await tester.tap(find.text('Mixed port'));
      await tester.pumpAndSettle();
      await _type(tester, '80');
      expect(find.text('A port from 1024 to 49151'), findsOneWidget);
      expect(container.read(patchClashConfigProvider).mixedPort, 7890);

      await _type(tester, '7891');
      expect(container.read(patchClashConfigProvider).mixedPort, 7891);
    });

    testWidgets('an extra port may not take the mixed one', (tester) async {
      final container = await pumpSettings(tester, const WorkModeView());
      expect(find.text('Off'), findsNWidgets(2));
      await tester.tap(find.text('HTTP port'));
      await tester.pumpAndSettle();
      await _type(tester, '7890');
      expect(
        find.text('Another inbound already uses this port'),
        findsOneWidget,
      );
      await _type(tester, '0');
      expect(container.read(patchClashConfigProvider).port, 0);
    });

    testWidgets('proxy exceptions open only with the system proxy on', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const WorkModeView());
      await tester.tap(find.text('Proxy exceptions'));
      await tester.pumpAndSettle();
      expect(find.text('Add an address'), findsNothing);

      await tester.tap(find.text('System proxy').last);
      await tester.pumpAndSettle();
      expect(container.read(vpnSettingProvider).systemProxy, isTrue);
      await tester.tap(find.text('Proxy exceptions'));
      await tester.pumpAndSettle();
      expect(find.text('Add an address'), findsOneWidget);
    });

    testWidgets('reset brings back the defaults of the page only', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const WorkModeView());
      container
          .read(patchClashConfigProvider.notifier)
          .update((s) => s.copyWith(mixedPort: 7000, allowLan: true));
      container
          .read(vpnSettingProvider.notifier)
          .update((s) => s.copyWith(enable: false, allowBypass: true));
      await tester.pumpAndSettle();
      await tester.tap(findTooltip('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset').last);
      await tester.pumpAndSettle();
      final config = container.read(patchClashConfigProvider);
      expect(config.mixedPort, 7890);
      expect(config.allowLan, isFalse);
      expect(container.read(vpnSettingProvider).enable, isTrue);
      expect(container.read(vpnSettingProvider).allowBypass, isTrue);
    });
  });

  group('Tunnel', () {
    testWidgets('MTU presets are segments; another value is «Custom»', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const TunnelView());
      container
          .read(patchClashConfigProvider.notifier)
          .update((s) => s.copyWith.tun(mtu: 9000));
      await tester.pumpAndSettle();
      expect(find.text('Custom · 9000'), findsOneWidget);

      await tester.tap(find.text('1500'));
      await tester.pumpAndSettle();
      expect(container.read(patchClashConfigProvider).tun.mtu, 1500);

      await tester.tap(find.text('Custom'));
      await tester.pumpAndSettle();
      await _type(tester, '600');
      expect(find.text('From 1280 to 9000'), findsWidgets);
      await _type(tester, '1420');
      expect(container.read(patchClashConfigProvider).tun.mtu, 1420);
    });

    testWidgets('IPv6 switches the tunnel, the core and DNS together', (
      tester,
    ) async {
      final container = await pumpSettings(tester, const TunnelView());
      await tester.tap(find.text('IPv6'));
      await tester.pumpAndSettle();
      expect(container.read(vpnSettingProvider).ipv6, isTrue);
      expect(container.read(patchClashConfigProvider).ipv6, isTrue);
      expect(container.read(patchClashConfigProvider).dns.ipv6, isTrue);
    });

    testWidgets('stack and routing are segments', (tester) async {
      final container = await pumpSettings(tester, const TunnelView());
      await tester.tap(find.text('gvisor'));
      await tester.pumpAndSettle();
      expect(
        container.read(patchClashConfigProvider).tun.stack,
        TunStack.gvisor,
      );

      await tester.tap(find.text('Bypass private networks'));
      await tester.pumpAndSettle();
      expect(
        container.read(networkSettingProvider).routeMode,
        RouteMode.bypassPrivate,
      );
      expect(
        find.text('Not used while “Bypass private networks” is chosen'),
        findsOneWidget,
      );
    });
  });

  group('DNS', () {
    testWidgets('off, the rest folds into the profile\'s DNS', (tester) async {
      await pumpSettings(tester, const DnsView());
      expect(find.text('The profile\'s DNS is used.'), findsOneWidget);
      expect(find.text('fakeIp'), findsNothing);
    });

    testWidgets('on: mode, servers and what to override', (tester) async {
      final container = await pumpSettings(tester, const DnsView());
      await tester.tap(find.text('Own DNS over the profile\'s'));
      await tester.pumpAndSettle();
      expect(find.text('https://9.9.9.9/dns-query'), findsOneWidget);
      expect(find.text('DoH'), findsNWidgets(2));

      await tester.tap(find.text('normal'));
      await tester.pumpAndSettle();
      final config = container.read(patchClashConfigProvider);
      expect(config.dns.enhancedMode, DnsMode.normal);
      expect(config.dnsOverrideKeys, {'enhanced-mode'});
      expect(find.text('1 of ${allDnsKeys.length}'), findsOneWidget);

      await tester.tap(findTooltip('Remove').first);
      await tester.pumpAndSettle();
      expect(container.read(patchClashConfigProvider).dns.nameserver, [
        'https://94.140.14.14/dns-query',
      ]);
    });

    testWidgets('the key list ticks and selects all', (tester) async {
      final container = await pumpSettings(tester, const DnsKeysView());
      expect(
        find.text('DNS · 0 of ${allDnsKeys.length} ticked'),
        findsOneWidget,
      );
      await tester.tap(find.text('listen'));
      await tester.pumpAndSettle();
      expect(container.read(patchClashConfigProvider).dnsOverrideKeys, {
        'listen',
      });
      await tester.tap(findTooltip('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select all'));
      await tester.pumpAndSettle();
      expect(
        container.read(patchClashConfigProvider).dnsOverrideKeys,
        allDnsKeys,
      );
    });

    testWidgets('a screen reader hears a key as a checkbox to press', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpSettings(tester, const DnsKeysView());
      final l = AppLocalizations.of(tester.element(find.byType(DnsKeysView)));
      expect(
        tester.getSemantics(find.text('listen')),
        matchesSemantics(
          isButton: true,
          hasCheckedState: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
          label: 'listen\n${dnsKeyDescription(l, 'listen')}',
        ),
      );
      semantics.dispose();
    });
  });
}
