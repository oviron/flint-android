import 'package:flint/common/constant.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/config.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/services/routing_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

Map<String, dynamic> _asMap(String yaml) =>
    Map<String, dynamic>.from(loadYaml(yaml) as YamlMap);

void main() {
  test('reads tun.exclude-package', () {
    const doc =
        'tun:\n  enable: true\n  exclude-package:\n    - com.a\n    - com.b\n';
    expect(ProfileRulesDocument(doc).excludedPackages, ['com.a', 'com.b']);
  });

  test('a tun built by YAML merge is not read as "no apps"', () {
    const doc =
        'defaults: &d\n  include-package: [com.a]\ntun:\n  <<: *d\n  enable: true\n';
    expect(ProfileRulesDocument(doc).tunPackagesConfig, isNull);
  });

  test('a file whose tun comes by root YAML merge is not read as "no apps"', () {
    const doc =
        'base: &b\n  tun:\n    include-package: [com.a]\n<<: *b\nmode: rule\n';
    expect(ProfileRulesDocument(doc).tunPackagesConfig, isNull);
  });

  test('an unparsable file is not read as "no apps"', () {
    expect(ProfileRulesDocument('tun: [a, b').tunPackagesConfig, isNull);
  });

  test('absent tun yields empty exclude list', () {
    expect(ProfileRulesDocument('mode: rule\n').excludedPackages, isEmpty);
  });

  test('writes exclude-package creating tun, round-trips, preserves rest', () {
    const doc = '# top\nmixed-port: 7890\nmode: rule\n';
    final out = ProfileRulesDocument(doc).withExcludedPackages(['com.x']);
    expect(ProfileRulesDocument(out).excludedPackages, ['com.x']);
    expect(out, contains('# top'));
    expect(out, contains('mixed-port: 7890'));
  });

  test('written exclude is read by aclFromTunYaml as a reject-list', () {
    const doc = 'tun:\n  enable: true\nmode: rule\n';
    final out = ProfileRulesDocument(doc).withExcludedPackages(['com.y']);
    final acl = aclFromTunYaml(_asMap(out));
    expect(acl, isNotNull);
    expect(acl!.mode, AccessControlMode.rejectSelected);
    expect(acl.rejectList, contains('com.y'));
  });

  test("another Flint build's sentinel stands for the running build", () {
    runningPackageName = 'io.github.oviron.flint.canary';
    addTearDown(() => runningPackageName = 'io.github.oviron.flint');
    const doc =
        'tun:\n  enable: true\n  exclude-package:\n    - io.github.oviron.flint\n';
    final acl = aclFromTunYaml(_asMap(doc));
    expect(acl!.rejectList, ['io.github.oviron.flint.canary']);
  });

  test('empty list removes the exclude-package key', () {
    const doc = 'tun:\n  enable: true\n  exclude-package:\n    - com.a\n';
    final out = ProfileRulesDocument(doc).withExcludedPackages([]);
    expect(ProfileRulesDocument(out).excludedPackages, isEmpty);
    expect(out, contains('enable: true'));
  });

  test('updating exclude preserves a sibling tun field', () {
    const doc = 'tun:\n  enable: true\n  stack: system\n';
    final out = ProfileRulesDocument(doc).withExcludedPackages(['com.z']);
    expect(out, contains('stack: system'));
    expect(ProfileRulesDocument(out).excludedPackages, ['com.z']);
  });

  test('reads tun.include-package', () {
    const doc =
        'tun:\n  enable: true\n  include-package:\n    - com.a\n    - com.b\n';
    expect(ProfileRulesDocument(doc).includedPackages, ['com.a', 'com.b']);
  });

  test('absent include-package yields empty list', () {
    expect(
      ProfileRulesDocument('tun:\n  enable: true\n').includedPackages,
      isEmpty,
    );
  });

  test('writes include-package, round-trips, preserves rest', () {
    const doc = '# top\nmode: rule\n';
    final out = ProfileRulesDocument(doc).withIncludedPackages(['com.x']);
    expect(ProfileRulesDocument(out).includedPackages, ['com.x']);
    expect(out, contains('# top'));
    expect(out, contains('mode: rule'));
  });

  test('written include is read by aclFromTunYaml as an accept-list', () {
    const doc = 'tun:\n  enable: true\n';
    final out = ProfileRulesDocument(doc).withIncludedPackages(['com.y']);
    final acl = aclFromTunYaml(_asMap(out));
    expect(acl, isNotNull);
    expect(acl!.mode, AccessControlMode.acceptSelected);
    expect(acl.acceptList, contains('com.y'));
  });

  test('empty list removes the include-package key', () {
    const doc = 'tun:\n  include-package:\n    - com.a\n';
    final out = ProfileRulesDocument(doc).withIncludedPackages([]);
    expect(ProfileRulesDocument(out).includedPackages, isEmpty);
  });

  test('writing include leaves a sibling exclude untouched', () {
    const doc = 'tun:\n  enable: true\n  exclude-package:\n    - com.keep\n';
    final out = ProfileRulesDocument(doc).withIncludedPackages(['com.in']);
    final back = ProfileRulesDocument(out);
    expect(back.includedPackages, ['com.in']);
    expect(back.excludedPackages, ['com.keep']);
  });

  group('3-way tunnel mode', () {
    test('neither include- nor exclude-package reads back as all mode', () {
      const doc = 'tun:\n  enable: true\nmode: rule\n';
      expect(RoutingModel.fromYaml(doc).tunnelMode, TunnelMode.all);
    });

    test('all mode writes neither include- nor exclude-package', () {
      const doc = 'tun:\n  enable: true\n';
      final out = RoutingModel.fromYaml(
        doc,
      ).copyWith(tunnelMode: TunnelMode.all).patchOnto(doc);
      final back = ProfileRulesDocument(out);
      expect(back.includedPackages, isEmpty);
      expect(back.excludedPackages, isEmpty);
    });

    test('all mode round-trips', () {
      const doc = 'tun:\n  enable: true\n';
      final out = RoutingModel.fromYaml(
        doc,
      ).copyWith(tunnelMode: TunnelMode.all).patchOnto(doc);
      expect(RoutingModel.fromYaml(out).tunnelMode, TunnelMode.all);
    });

    // All mode has no OS-level exception (the tunnel takes every app), so an
    // app sent outside the VPN is kept as an in-tunnel PROCESS-NAME,DIRECT rule,
    // the same meaning «outside the VPN» has for any rule. Writing an exclusion
    // instead would silently turn the profile into «all except».
    const allModeProfile = '''
tun:
  enable: true
proxy-groups:
  - {name: PROXY, type: select, proxies: [DIRECT]}
rules:
  - PROCESS-NAME,com.bank.app,DIRECT
  - MATCH,PROXY
''';

    test('all mode keeps an app sent outside the VPN as a DIRECT rule', () {
      final m = RoutingModel.fromYaml(allModeProfile);
      expect(m.tunnelMode, TunnelMode.all);
      expect(m.apps.single.dest, toBypass);
      final out = m.patchOnto(allModeProfile);
      final back = ProfileRulesDocument(out);
      expect(
        back.rules.map((r) => r.serialize()),
        contains('PROCESS-NAME,com.bank.app,DIRECT'),
      );
      expect(back.excludedPackages, isEmpty);
      expect(back.includedPackages, isEmpty);
      final again = RoutingModel.fromYaml(out);
      expect(again.tunnelMode, TunnelMode.all);
      expect(again.apps.single.packageName, 'com.bank.app');
      expect(again.apps.single.dest, toBypass);
    });

    test('all mode writes a new outside-the-VPN app route', () {
      const doc = 'tun:\n  enable: true\nrules:\n  - MATCH,PROXY\n';
      final m = RoutingModel.fromYaml(doc).copyWith(
        apps: const [
          AppAssignment(packageName: 'com.bank.app', dest: toBypass),
        ],
      );
      final out = m.patchOnto(doc);
      expect(
        ProfileRulesDocument(out).rules.map((r) => r.serialize()),
        contains('PROCESS-NAME,com.bank.app,DIRECT'),
      );
      expect(RoutingModel.fromYaml(out).apps.single.dest, toBypass);
    });

    test('include-only still reads as whitelist', () {
      const doc = 'tun:\n  include-package:\n    - com.a\n';
      expect(RoutingModel.fromYaml(doc).tunnelMode, TunnelMode.whitelist);
    });

    test('exclude-only still reads as blacklist', () {
      const doc = 'tun:\n  exclude-package:\n    - com.a\n';
      expect(RoutingModel.fromYaml(doc).tunnelMode, TunnelMode.blacklist);
    });

    test('sentinel-only whitelist is not all mode', () {
      const doc = 'tun:\n  include-package:\n    - io.github.oviron.flint\n';
      final model = RoutingModel.fromYaml(doc);
      expect(model.tunnelMode, TunnelMode.whitelist);
      expect(model.degenerateBoth, isFalse);
    });

    test('both keys present read as whitelist and flag degenerateBoth', () {
      const doc =
          'tun:\n'
          '  include-package:\n    - com.a\n    - com.b\n'
          '  exclude-package:\n    - com.b\n';
      final model = RoutingModel.fromYaml(doc);
      expect(model.tunnelMode, TunnelMode.whitelist);
      expect(model.degenerateBoth, isTrue);
    });

    test('normalizing a both profile writes include minus exclude', () {
      const doc =
          'tun:\n'
          '  include-package:\n    - com.a\n    - com.b\n'
          '  exclude-package:\n    - com.b\n    - com.c\n';
      final normalized = RoutingModel.fromYaml(
        doc,
      ).copyWith(tunnelMode: TunnelMode.whitelist, degenerateBoth: false);
      final back = ProfileRulesDocument(normalized.patchOnto(doc));
      expect(back.includedPackages, ['com.a']);
      expect(back.excludedPackages, isEmpty);
    });
  });

  group('sameTunnelApps', () {
    const accept = AccessControlProps(
      enable: true,
      mode: AccessControlMode.acceptSelected,
      acceptList: ['com.a', 'com.b'],
    );

    test('order, sort and filters are not a change', () {
      final other = accept.copyWith(
        acceptList: ['com.b', 'com.a'],
        sort: AccessSortType.name,
        isFilterSystemApp: false,
      );
      expect(accept.sameTunnelApps(other), isTrue);
    });

    test('the inactive list is not a change', () {
      expect(
        accept.sameTunnelApps(accept.copyWith(rejectList: ['com.c'])),
        isTrue,
      );
    });

    test('lists do not matter while disabled', () {
      const off = AccessControlProps();
      expect(off.sameTunnelApps(off.copyWith(rejectList: ['com.a'])), isTrue);
    });

    test('another app set is a change', () {
      expect(
        accept.sameTunnelApps(accept.copyWith(acceptList: ['com.a'])),
        isFalse,
      );
    });

    test('switching the mode or turning it off is a change', () {
      expect(
        accept.sameTunnelApps(
          accept.copyWith(mode: AccessControlMode.rejectSelected),
        ),
        isFalse,
      );
      expect(accept.sameTunnelApps(accept.copyWith(enable: false)), isFalse);
    });
  });

  group('resolveEffectiveAccessControl', () {
    const enabledGui = AccessControlProps(
      enable: true,
      mode: AccessControlMode.acceptSelected,
      acceptList: ['com.only'],
    );

    test('all mode ignores the global filter and disables the ACL', () {
      // Both tun keys absent (TunnelMode.all). "All apps" must mean all apps,
      // never the stale global Tools filter.
      final acl = resolveEffectiveAccessControl(
        isGlobalMode: false,
        guiAcl: enabledGui,
        profileAcl: null,
        profileConfig: _asMap('tun:\n  enable: true\nmode: rule\n'),
      );
      expect(acl.enable, isFalse);
    });

    test('legacy profile with no tun section also disables the ACL', () {
      final acl = resolveEffectiveAccessControl(
        isGlobalMode: false,
        guiAcl: enabledGui,
        profileAcl: null,
        profileConfig: _asMap('mode: rule\n'),
      );
      expect(acl.enable, isFalse);
    });

    test('global routing mode disables the ACL', () {
      final acl = resolveEffectiveAccessControl(
        isGlobalMode: true,
        guiAcl: enabledGui,
        profileAcl: null,
        profileConfig: _asMap('tun:\n  include-package:\n    - com.a\n'),
      );
      expect(acl.enable, isFalse);
    });

    test('an enabled per-profile ACL wins', () {
      const profileAcl = AccessControlProps(
        enable: true,
        mode: AccessControlMode.rejectSelected,
        rejectList: ['com.blocked'],
      );
      final acl = resolveEffectiveAccessControl(
        isGlobalMode: false,
        guiAcl: enabledGui,
        profileAcl: profileAcl,
        profileConfig: _asMap('tun:\n  enable: true\nmode: rule\n'),
      );
      expect(acl, profileAcl);
    });

    test('whitelist config yields an accept-list from the tun packages', () {
      final acl = resolveEffectiveAccessControl(
        isGlobalMode: false,
        guiAcl: enabledGui,
        profileAcl: null,
        profileConfig: _asMap('tun:\n  include-package:\n    - com.y\n'),
      );
      expect(acl.enable, isTrue);
      expect(acl.mode, AccessControlMode.acceptSelected);
      expect(acl.acceptList, ['com.y']);
    });

    test('unreadable profile config disables the ACL', () {
      final acl = resolveEffectiveAccessControl(
        isGlobalMode: false,
        guiAcl: enabledGui,
        profileAcl: null,
        profileConfig: null,
      );
      expect(acl.enable, isFalse);
    });

    test('both tun keys present subtract exclude from include', () {
      final acl = resolveEffectiveAccessControl(
        isGlobalMode: false,
        guiAcl: enabledGui,
        profileAcl: null,
        profileConfig: _asMap(
          'tun:\n'
          '  include-package:\n    - com.a\n    - com.b\n'
          '  exclude-package:\n    - com.b\n',
        ),
      );
      expect(acl.enable, isTrue);
      expect(acl.mode, AccessControlMode.acceptSelected);
      expect(acl.acceptList, ['com.a']);
    });

    test('a fully-covered include leaves only Flint, as the editor shows', () {
      const yaml =
          'tun:\n'
          '  include-package:\n    - com.b\n'
          '  exclude-package:\n    - com.b\n';
      final acl = resolveEffectiveAccessControl(
        isGlobalMode: false,
        guiAcl: enabledGui,
        profileAcl: null,
        profileConfig: _asMap(yaml),
      );
      expect(acl.enable, isTrue);
      expect(acl.mode, AccessControlMode.acceptSelected);
      // The VPN service adds Flint itself to an accept-list.
      expect(acl.acceptList, isEmpty);
      final m = RoutingModel.fromYaml(yaml);
      expect(m.tunnelMode, TunnelMode.whitelist);
      expect(m.apps.where((a) => a.dest is! ToBypass), isEmpty);
    });

    test('a disabled per-profile ACL falls through to the tun packages', () {
      const disabledProfile = AccessControlProps(
        enable: false,
        mode: AccessControlMode.acceptSelected,
        acceptList: ['com.ignored'],
      );
      final acl = resolveEffectiveAccessControl(
        isGlobalMode: false,
        guiAcl: enabledGui,
        profileAcl: disabledProfile,
        profileConfig: _asMap('tun:\n  exclude-package:\n    - com.b\n'),
      );
      expect(acl.enable, isTrue);
      expect(acl.mode, AccessControlMode.rejectSelected);
      expect(acl.rejectList, ['com.b']);
    });
  });
}
