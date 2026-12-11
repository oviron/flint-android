import 'package:collection/collection.dart';
import 'package:flint/common/yaml.dart';
import 'package:yaml/yaml.dart';
import 'package:yaml_edit/yaml_edit.dart';

import 'group_spec.dart';
import 'provider_spec.dart';
import 'rule_codec.dart';
import 'yaml_guard.dart';

export 'yaml_guard.dart' show ProfileRulesWriteException, YamlSectionException;

// yaml_edit rewrites a block whole: comments inside it are best-effort, but
// keys/ordering/comments outside the block survive.
class ProfileRulesDocument {
  final String raw;

  ProfileRulesDocument(this.raw);

  // A half-written file yields null instead of throwing.
  late final YamlMap? _root = _parseRoot();

  YamlMap? _parseRoot() {
    try {
      final doc = loadYaml(raw);
      return doc is YamlMap ? doc : null;
    } on YamlException {
      return null;
    }
  }

  // A half-written file must not throw: returns empty when unparseable.
  List<RoutingRule> get rules => parseRoutingRules(ruleLines);

  // The same as they are written.
  List<String> get ruleLines {
    final node = _root?['rules'];
    if (node is! YamlList) return const [];
    return [for (final line in node) line.toString()];
  }

  // Throws ProfileRulesWriteException when the root is not a YAML map.
  String withRules(List<RoutingRule> rules) =>
      _withSection('rules', serializeRoutingRules(rules));

  // The file with [value] as its top-level [section], or without it when
  // [value] is null; as it is when it has that already. Throws
  // [YamlSectionException] when yaml_edit cannot write it.
  String _withSection(String section, Object? value) {
    final editor = _mapEditor();
    return writingSection(raw, section, () {
      final root = editor.parseAt([]) as YamlMap;
      final has = root.containsKey(section);
      if (value == null) {
        if (!has) return raw;
        editor.remove([section]);
      } else if (has &&
          const DeepCollectionEquality().equals(
            yamlToDart(root[section]),
            value,
          )) {
        return raw;
      } else {
        editor.update([section], value);
      }
      return _render(editor);
    });
  }

  String withRuleLines(List<String> lines) =>
      withRules([for (final line in lines) PassthroughRule(line)]);

  /// The file with [rules] as its `rules:`, written as a patch: only the
  /// lines between the first and the last that differ are written, so the
  /// rest keep their quoting, comments and place. A file whose `rules:` is
  /// not a list is written whole ([withRules]).
  String withRulesPatched(List<RoutingRule> rules) {
    if (_root?['rules'] is! YamlList) return withRules(rules);
    final was = ruleLines;
    final now = serializeRoutingRules(rules);
    var start = 0;
    while (start < was.length &&
        start < now.length &&
        was[start] == now[start]) {
      start++;
    }
    var wasEnd = was.length;
    var nowEnd = now.length;
    while (wasEnd > start &&
        nowEnd > start &&
        was[wasEnd - 1] == now[nowEnd - 1]) {
      wasEnd--;
      nowEnd--;
    }
    if (wasEnd == start && nowEnd == start) return raw;
    final editor = _mapEditor();
    return writingSection(raw, 'rules', () {
      final taken = wasEnd - start;
      final given = nowEnd - start;
      final common = taken < given ? taken : given;
      for (var i = 0; i < common; i++) {
        editor.update(['rules', start + i], now[start + i]);
      }
      for (var i = wasEnd - 1; i >= start + common; i--) {
        editor.remove(['rules', i]);
      }
      for (var i = start + common; i < nowEnd; i++) {
        editor.insertIntoList(['rules'], i, now[i]);
      }
      return _render(editor);
    });
  }

  // tun.exclude-package: the blacklist (these bypass the tunnel).
  List<String> get excludedPackages => _tunPackages('exclude-package');

  // tun.include-package: the whitelist (only these enter the tunnel). Its
  // presence is how the screen derives whitelist vs blacklist mode.
  List<String> get includedPackages => _tunPackages('include-package');

  Map<String, List<RoutingRule>> get subRules {
    final node = _root?['sub-rules'];
    if (node is! YamlMap) return const {};
    final out = <String, List<RoutingRule>>{};
    for (final entry in node.entries) {
      final value = entry.value;
      out[entry.key.toString()] = value is YamlList
          ? parseRoutingRules(value.map((e) => e.toString()).toList())
          : const [];
    }
    return out;
  }

  String withSubRules(Map<String, List<RoutingRule>> subRules) => _withSection(
    'sub-rules',
    subRules.isEmpty
        ? null
        : {
            for (final e in subRules.entries)
              e.key: serializeRoutingRules(e.value),
          },
  );

  List<String> get proxyNames {
    final node = _root?['proxies'];
    if (node is! YamlList) return const [];
    return [
      for (final p in node)
        if (p is YamlMap && p['name'] != null) p['name'].toString(),
    ];
  }

  List<Map<String, dynamic>> get proxies {
    final node = _root?['proxies'];
    if (node is! YamlList) return const [];
    return [
      for (final p in node)
        if (p is YamlMap) (yamlToDart(p) as Map).cast<String, dynamic>(),
    ];
  }

  String withProxies(List<Map<String, dynamic>> proxies) =>
      _withSection('proxies', proxies.isEmpty ? null : proxies);

  List<GroupSpec> get proxyGroups {
    final node = _root?['proxy-groups'];
    if (node is! YamlList) return const [];
    return [
      for (final g in node)
        if (g is YamlMap) GroupSpec.fromYaml(g),
    ];
  }

  String withProxyGroups(List<GroupSpec> groups) =>
      _withSection('proxy-groups', [for (final g in groups) g.raw]);

  Map<String, ProviderSpec> get proxyProviders => _providers('proxy-providers');

  Map<String, ProviderSpec> get ruleProviders => _providers('rule-providers');

  Map<String, ProviderSpec> _providers(String key) {
    final node = _root?[key];
    if (node is! YamlMap) return const {};
    final out = <String, ProviderSpec>{};
    for (final e in node.entries) {
      final value = e.value;
      if (value is YamlMap) {
        out[e.key.toString()] = ProviderSpec.fromYaml(value);
      }
    }
    return out;
  }

  String withProxyProviders(Map<String, ProviderSpec> providers) =>
      _withProviders('proxy-providers', providers);

  String withRuleProviders(Map<String, ProviderSpec> providers) =>
      _withProviders('rule-providers', providers);

  String _withProviders(String key, Map<String, ProviderSpec> providers) =>
      _withSection(
        key,
        providers.isEmpty
            ? null
            : {for (final e in providers.entries) e.key: e.value.raw},
      );

  // yaml_edit emits `/` as YAML-1.1 `\/` in double-quoted scalars; mihomo's Go
  // yaml.v3 rejects `\/` (unknown escape) though it decodes to the same `/`.
  // Dart's lenient parser accepts `\/`, so a re-parse round-trip never sees it.
  static String _render(YamlEditor editor) =>
      editor.toString().replaceAll(r'\/', '/');

  // Wraps a malformed file as a ProfileRulesWriteException the controller
  // catches, instead of an uncaught YamlException from the editor constructor.
  YamlEditor _mapEditor() {
    final YamlEditor editor;
    final Object? root;
    try {
      editor = YamlEditor(raw);
      root = editor.parseAt([]);
    } on YamlException catch (e) {
      throw ProfileRulesWriteException(
        'config is not valid: ${yamlErrorText(e)}',
      );
    }
    if (root is! YamlMap) {
      throw const ProfileRulesWriteException('config root is not a YAML map');
    }
    return editor;
  }

  // The tun package lists in the shape the core's getConfig gives them, or
  // null when the file is not a YAML map: "no apps listed" and "could not
  // read" must not look alike, since the first puts every app in the tunnel.
  // A file or tun that takes keys by YAML merge (`<<`) is read by the core
  // only: Dart's parser leaves `<<` as a key.
  Map<String, dynamic>? get tunPackagesConfig =>
      _root == null ||
          _root.containsKey('<<') ||
          (_root['tun'] is YamlMap && _root['tun'].containsKey('<<'))
      ? null
      : {
          'tun': {
            'include-package': includedPackages,
            'exclude-package': excludedPackages,
          },
        };

  List<String> _tunPackages(String key) {
    final tun = _root?['tun'];
    final node = tun is YamlMap ? tun[key] : null;
    if (node is! YamlList) return const [];
    return node.whereType<String>().toList();
  }

  String withExcludedPackages(List<String> packages) =>
      _withTunPackages('exclude-package', packages);

  String withIncludedPackages(List<String> packages) =>
      _withTunPackages('include-package', packages);

  String _withTunPackages(String key, List<String> packages) {
    final editor = _mapEditor();
    return writingSection(raw, 'tun', () {
      final tun = (editor.parseAt([]) as YamlMap)['tun'];
      if (packages.isEmpty) {
        if (tun is YamlMap && tun.containsKey(key)) {
          editor.remove(['tun', key]);
        }
      } else if (tun is YamlMap) {
        editor.update(['tun', key], packages);
      } else {
        editor.update(['tun'], {key: packages});
      }
      return _render(editor);
    });
  }
}
