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

  /// The file without the lines numbered [gone] of its rules, or of
  /// [scenario]: where each stands on a line of its own, the rest of the text
  /// is left exactly as it is.
  String withoutRuleLines(Set<int> gone, {String? scenario}) {
    if (gone.isEmpty) return raw;
    List<T> left<T>(Iterable<T> list) => [
      for (final (i, item) in list.indexed)
        if (!gone.contains(i)) item,
    ];
    Object? list = _root?['rules'];
    if (scenario != null) {
      list = switch (_root?['sub-rules']) {
        final YamlMap all =>
          all.entries.firstWhereOrNull((e) => '${e.key}' == scenario)?.value,
        _ => null,
      };
    }
    if (list is YamlList && gone.length < list.length) {
      final text = raw.split('\n');
      final at = {for (final i in gone) list.nodes[i].span.start.line};
      final cut = [
        for (final (i, line) in text.indexed)
          if (!at.contains(i)) line,
      ].join('\n');
      // Anything else the cut took (an anchor, another list) shows here.
      final want = yamlToDart(_root)! as Map;
      if (scenario == null) {
        want['rules'] = left(want['rules'] as List);
      } else {
        (want['sub-rules'] as Map)[scenario] = left(list.map(yamlToDart));
      }
      if (at.every((i) => _listItem.hasMatch(text[i])) &&
          const DeepCollectionEquality().equals(
            yamlToDart(ProfileRulesDocument(cut)._root),
            want,
          )) {
        return cut;
      }
    }
    return scenario == null
        ? withRuleLines(left(ruleLines))
        : withSubRules({
            for (final e in subRules.entries)
              e.key: e.key == scenario ? left(e.value) : e.value,
          });
  }

  static final _listItem = RegExp(r'^\s*-\s');

  String withRuleLines(List<String> lines) =>
      withRules([for (final line in lines) PassthroughRule(line)]);

  // tun.exclude-package: the blacklist (these bypass the tunnel).
  List<String> get excludedPackages => _tunPackages('exclude-package');

  // tun.include-package: the whitelist (only these enter the tunnel). Its
  // presence is how the screen derives whitelist vs blacklist mode.
  List<String> get includedPackages => _tunPackages('include-package');

  List<String> get subRuleNames {
    final node = _root?['sub-rules'];
    if (node is! YamlMap) return const [];
    return node.keys.map((e) => e.toString()).toList();
  }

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
