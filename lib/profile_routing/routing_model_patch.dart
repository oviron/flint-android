part of 'routing_model.dart';

// Writing what an edit changed into the profile, and nothing else: the
// servers, groups and lists it changed ([patchProfile]), then the lines of
// the rules it adds, takes out or moves, and the tunnel apps it adds or
// takes out ([patchRouting]).

/// [yaml] with [change] made to its routing model, written as a patch of
/// only what the change touched: the servers, groups and lists that changed
/// ([patchProfile]), then the rules, scenarios and tunnel apps
/// ([patchRouting]). Everything else stays byte for byte. Every edit of a
/// profile is written this way. Null when [change] gives null.
///
/// [renamed] names the nodes or groups the change renamed and
/// [renamedLists] the lists, so the rule lines that name them follow; a
/// renamed list keeps its provider settings (headers, path, interval) under
/// the new key.
String? patchModel(
  String yaml,
  RoutingModel? Function(RoutingModel model) change, {
  Map<String, String> renamed = const {},
  Map<String, String> renamedLists = const {},
}) {
  final model = RoutingModel.fromYaml(yaml);
  final next = change(model);
  if (next == null) return null;
  var base = yaml;
  if (renamedLists.isNotEmpty) {
    final doc = ProfileRulesDocument(yaml);
    base = doc.withRuleProviders({
      for (final e in doc.ruleProviders.entries)
        renamedLists[e.key] ?? e.key: e.value,
    });
  }
  final named = patchProfile(
    yaml,
    before: model.sectionsToYaml(yaml),
    after: next.sectionsToYaml(base),
    renamed: renamed,
    renamedLists: renamedLists,
  );
  if (renamed.isEmpty && renamedLists.isEmpty) {
    return patchRouting(named, was: model, now: next);
  }
  // The rule lines follow a rename by themselves. What else the change did
  // to the routing is written on top, from the model the renamed file reads
  // as; the lines the change kept as written are renamed in it too, so they
  // are not taken for changes.
  String rename(String line) => renamedRuleLine(line, renamed, renamedLists);
  return patchRouting(
    named,
    was: RoutingModel.fromYaml(named),
    now: _withLinesRenamed(next, rename),
  );
}

// [m] with the rule lines it keeps as written passed through [rename].
RoutingModel _withLinesRenamed(
  RoutingModel m,
  String Function(String line) rename,
) {
  RoutingRule line(RoutingRule r) => RoutingRule.parse(rename(r.serialize()));
  ScenarioRule rule(ScenarioRule r) => r is RawScenarioRule
      ? RawScenarioRule(line(r.raw), priority: r.priority, origin: r.origin)
      : r;
  return RoutingModel(
    exitGroup: m.exitGroup,
    lists: m.lists,
    scenarios: [
      for (final s in m.scenarios)
        Scenario(
          name: s.name,
          rules: [for (final r in s.rules) rule(r)],
          defaultDest: s.defaultDest,
        ),
    ],
    apps: m.apps,
    globalRules: [for (final r in m.globalRules) rule(r)],
    defaultRoute: m.defaultRoute,
    terminalRaw: switch (m.terminalRaw) {
      final t? => line(t),
      null => null,
    },
    afterMatch: [for (final r in m.afterMatch) PassthroughRule(rename(r.raw))],
    servers: m.servers,
    groups: m.groups,
    tunnelMode: m.tunnelMode,
    degenerateBoth: m.degenerateBoth,
  );
}

/// [file], which reads as [was] but for its servers, groups and lists, with
/// what [now] changes of its rules, scenarios and tunnel apps: the routing
/// half of [patchModel]. An edit that changes none of what routes traffic
/// writes none of it, even when the exit group it reads moves, so a group or
/// node edit never reroutes. Otherwise only the edit's own lines are
/// written: those it takes out go, those it adds or moves go in where the
/// model places them ([RuleTier]) next to the lines around them, and every
/// other line stays as it is written, where it is.
String patchRouting(
  String file, {
  required RoutingModel was,
  required RoutingModel now,
}) {
  if (_sameRouting(now, was)) return file;
  // A scenario renamed is renamed in the text first, its key and every line
  // that names it where it stands; the rest is what else the edit changed.
  final renames = _scenarioRenames(was, now);
  var out = file;
  if (renames.isNotEmpty) {
    out = _renameScenarios(file, renames);
    was = RoutingModel.fromYaml(out);
    if (_sameRouting(now, was)) return out;
  }
  out = _patchScenarios(out, was, now);
  if (!_samePackages(now, was)) out = _patchTunnelPackages(out, was, now);
  return _patchRules(out, was, now);
}

// The scenarios [now] has in place of those of [was] under another name:
// the same place, a name that is new and one that is gone.
Map<String, String> _scenarioRenames(RoutingModel was, RoutingModel now) {
  final wasNames = {for (final s in was.scenarios) s.name};
  final nowNames = {for (final s in now.scenarios) s.name};
  return {
    for (var i = 0; i < min(was.scenarios.length, now.scenarios.length); i++)
      if (was.scenarios[i].name case final from
          when !nowNames.contains(from) &&
              !wasNames.contains(now.scenarios[i].name))
        from: now.scenarios[i].name,
  };
}

// Whether [a] routes as [b] does, whatever group is the exit.
bool _sameRouting(RoutingModel a, RoutingModel b) =>
    _samePackages(a, b) &&
    a.defaultRoute == b.defaultRoute &&
    a.terminalRaw == b.terminalRaw &&
    const ListEquality<RoutingRule>().equals(a.afterMatch, b.afterMatch) &&
    const ListEquality<(ScenarioRule, bool)>().equals(
      [for (final r in a.globalRules) (r, _hasPriority(r))],
      [for (final r in b.globalRules) (r, _hasPriority(r))],
    ) &&
    const ListEquality<Scenario>(
      _SameScenario(),
    ).equals(a.scenarios, b.scenarios);

// Whether the tunnel's apps of [a] are written as those of [b].
bool _samePackages(RoutingModel a, RoutingModel b) =>
    a.tunnelMode == b.tunnelMode &&
    a.degenerateBoth == b.degenerateBoth &&
    const ListEquality<(String, Destination)>().equals(
      [for (final x in a.apps) (x.packageName, x.dest)],
      [for (final x in b.apps) (x.packageName, x.dest)],
    );

class _SameScenario extends DefaultEquality<Scenario> {
  const _SameScenario();

  @override
  bool equals(Object? a, Object? b) =>
      a is Scenario &&
      b is Scenario &&
      a.name == b.name &&
      a.defaultDest == b.defaultDest &&
      const ListEquality<ScenarioRule>().equals(a.rules, b.rules);
}

// A line of a list as the model writes it, [rule] (none for an app that
// needs no line), with the lines of the file it stands for: before the edit
// those it has, after it those it keeps, none for a line it adds or changes.
// One it changes names the line it [replaced].
typedef _Line = ({RoutingRule? rule, List<int> at, int? replaced});

// What stands for the terminal MATCH among the lines.
const _match = #match;

// The rules: rows by the line they came from, apps by package, the MATCH and
// what is below it by their place.
String _patchRules(String yaml, RoutingModel was, RoutingModel now) {
  final file = ProfileRulesDocument(yaml).rules;
  final match = file.indexWhere(isMatchRule);
  final live = match == -1 ? file.length : match;
  final wasIn = _tunnelPackages(was);
  final nowIn = _tunnelPackages(now);

  final before = <(Object, _Line)>[
    for (final (source, rule) in _rulesBlock(was, file))
      (
        source,
        (
          rule: rule,
          at: switch (source) {
            ScenarioRule(:final origin?) when origin.line < live => [
              origin.line,
            ],
            AppAssignment(:final packageName) => [
              for (var i = 0; i < live; i++)
                if (appRoutePackage(file[i]) == packageName) i,
            ],
            _match when match != -1 => [match],
            (#after, final int i) => [match + 1 + i],
            _ => const <int>[],
          },
          replaced: null,
        ),
      ),
  ];
  final used = <int>{};
  List<int>? kept(bool Function(Object source) same) {
    for (final (j, (source, line)) in before.indexed) {
      if (used.contains(j) || !same(source)) continue;
      used.add(j);
      return line.at;
    }
    return null;
  }

  final sameMatch =
      was.defaultRoute == now.defaultRoute &&
      was.terminalRaw == now.terminalRaw &&
      (was.defaultRoute is! ToVpn || was.exitGroup == now.exitGroup);
  // The first line of the file that stood for what [same] picks.
  int? first(bool Function(Object source) same) => before
      .firstWhereOrNull((e) => same(e.$1) && e.$2.at.isNotEmpty)
      ?.$2
      .at
      .first;

  final after = <_Line>[];
  for (final (source, rule) in _rulesBlock(now, file)) {
    final (at, replaced) = switch (source) {
      final ScenarioRule r when r.origin != null => (
        kept(
          (b) =>
              b is ScenarioRule &&
              b.origin?.line == r.origin!.line &&
              b == r &&
              _hasPriority(b) == _hasPriority(r),
        ),
        first((b) => b is ScenarioRule && b.origin?.line == r.origin!.line),
      ),
      // An app keeps its lines while it goes where it did; one a mode
      // switch takes out of the list of apps that had it gets a line.
      final AppAssignment a => (
        kept(
          (b) =>
              b is AppAssignment &&
              b.packageName == a.packageName &&
              b.dest == a.dest &&
              (_member(wasIn, a.packageName) == _member(nowIn, a.packageName) ||
                  before.any((e) => identical(e.$1, b) && e.$2.at.isNotEmpty)),
        ),
        first((b) => b is AppAssignment && b.packageName == a.packageName),
      ),
      _match => (
        sameMatch ? kept((b) => b == _match) : null,
        first((b) => b == _match),
      ),
      (#after, final int i)
          when i < was.afterMatch.length &&
              now.afterMatch[i] == was.afterMatch[i] =>
        (kept((b) => b == (#after, i)), null),
      _ => (null, null),
    };
    after.add((
      // Kept where the file has no line for it (an app only in a list of
      // the tunnel): none is written.
      rule: at != null && at.isEmpty ? null : rule,
      at: at ?? const [],
      replaced: at == null ? replaced : null,
    ));
  }
  return _patchList(
    yaml,
    const ['rules'],
    [for (final (_, line) in before) line],
    after,
  );
}

// Which of the tunnel's app lists [packages] put [packageName] in.
(bool, bool) _member(
  ({List<String> include, List<String> exclude}) packages,
  String packageName,
) => (
  packages.include.contains(packageName),
  packages.exclude.contains(packageName),
);

// The scenarios: one deleted loses its block, one added gets one; in the
// others, their lines.
String _patchScenarios(String yaml, RoutingModel was, RoutingModel now) {
  if (was.exitGroup == now.exitGroup &&
      const ListEquality<Scenario>(
        _SameScenario(),
      ).equals(was.scenarios, now.scenarios)) {
    return yaml;
  }
  final nowNames = {for (final s in now.scenarios) s.name};
  final from = <String, Scenario>{
    for (final s in was.scenarios)
      if (nowNames.contains(s.name)) s.name: s,
  };
  var out = yaml;
  final gone = [
    for (final s in was.scenarios)
      if (!from.values.contains(s)) s.name,
  ];
  if (gone.isNotEmpty) {
    out = writingSection(out, 'sub-rules', () {
      final editor = YamlEditor(out);
      if (gone.length == was.scenarios.length && now.scenarios.isEmpty) {
        editor.remove(['sub-rules']);
      } else {
        for (final name in gone) {
          editor.remove(['sub-rules', name]);
        }
      }
      return editor.toString();
    });
  }
  for (final s in now.scenarios) {
    final old = from[s.name];
    if (old == null) {
      out = _addScenario(out, s.name, [
        for (final r in _scenarioToRules(now, s)) r.serialize(),
      ]);
      continue;
    }
    out = _patchList(
      out,
      ['sub-rules', s.name],
      _scenarioLines(was, old, null),
      _scenarioLines(now, s, (old, was)),
    );
  }
  return out;
}

// The lines of [s]; with [old], those it keeps of it.
List<_Line> _scenarioLines(
  RoutingModel m,
  Scenario s,
  (Scenario, RoutingModel)? old,
) {
  final rows = _rowsToRules(m, s.rules);
  final sameDefault = switch (old) {
    null => true,
    (final o, final was) =>
      o.defaultDest == s.defaultDest &&
          (s.defaultDest is! ToVpn || was.exitGroup == m.exitGroup),
  };
  // Each line of the file is kept once: of two equal rows that name it (one
  // an undo brings back), the second is written anew.
  final taken = <int>{};
  bool had(int line, {ScenarioRule? same}) {
    final found = old!.$1.rules.any(
      (b) => b.origin?.line == line && (same == null || b == same),
    );
    return same == null ? found : found && taken.add(line);
  }

  final oldDefault = old == null
      ? s.rules.length
      : old.$1.defaultDest == null
      ? null
      : old.$1.rules.length;
  return [
    for (final (i, r) in s.rules.indexed)
      switch ((r.origin, old)) {
        (final o?, null) => (rule: rows[i], at: [o.line], replaced: null),
        (final o?, _) when had(o.line, same: r) => (
          rule: rows[i],
          at: [o.line],
          replaced: null,
        ),
        (final o?, _) when had(o.line) => (
          rule: rows[i],
          at: const <int>[],
          replaced: o.line,
        ),
        _ => (rule: rows[i], at: const <int>[], replaced: null),
      },
    if (s.defaultDest case final def?)
      (
        rule: TypedRule(
          action: RuleAction.MATCH,
          value: '',
          target: _targetOf(m, def),
        ),
        at: sameDefault && oldDefault != null ? [oldDefault] : const <int>[],
        replaced: sameDefault ? null : oldDefault,
      ),
  ];
}

String _addScenario(String yaml, String name, List<String> lines) =>
    writingSection(yaml, 'sub-rules', () {
      final editor = YamlEditor(yaml);
      if (_nodeAt(yaml, const ['sub-rules']) is YamlMap) {
        editor.update(['sub-rules', name], lines);
      } else {
        editor.update(['sub-rules'], {name: lines});
      }
      return unescapeNewSlashes(yaml, editor.toString());
    });

// [yaml] with each scenario of [renames] renamed: its key, and every line of
// the rules (also below the MATCH) and of the scenarios that sends to it.
// Each changes in place; nothing else of the text does.
String _renameScenarios(String yaml, Map<String, String> renames) {
  var out = yaml;
  for (final MapEntry(key: from, value: to) in renames.entries) {
    out = _renameKey(out, 'sub-rules', from, to);
  }
  final root = _nodeAt(out, const []);
  if (root is! YamlMap) return out;
  // A set: scenarios may share their lines through a YAML anchor.
  final edits = <({int start, int end, String text})>{};
  void rename(Object? list) {
    if (list is! YamlList) return;
    for (final node in list.nodes) {
      if (node is! YamlScalar) continue;
      var line = '${node.value}';
      for (final MapEntry(key: from, value: to) in renames.entries) {
        line = renamedScenarioLine(line, from, to) ?? line;
      }
      if (line == '${node.value}') continue;
      final raw = out.substring(node.span.start.offset, node.span.end.offset);
      final quote = raw.startsWith('"') || raw.startsWith("'") ? raw[0] : '';
      edits.add((
        start: node.span.start.offset,
        end: node.span.end.offset,
        text: '$quote$line$quote',
      ));
    }
  }

  rename(root['rules']);
  if (root['sub-rules'] case final YamlMap bodies) {
    bodies.values.forEach(rename);
  }
  for (final e in edits.sorted((a, b) => b.start - a.start)) {
    out = out.replaceRange(e.start, e.end, e.text);
  }
  return out;
}

// [yaml] with the key [from] of the map [section] named [to], its value
// left as it is written.
String _renameKey(String yaml, String section, String from, String to) {
  final map = _nodeAt(yaml, [section]);
  if (map is! YamlMap) return yaml;
  for (final key in map.nodes.keys.cast<YamlNode>()) {
    if ('${key.value}' != from) continue;
    final (start, end) = (key.span.start.offset, key.span.end.offset);
    // A key written as an alias stands where its anchor is: renaming that
    // would rename the anchor's other uses too, so it is the YAML's to do.
    final raw = yaml.substring(start, end);
    if (start < map.span.start.offset ||
        end > map.span.end.offset ||
        !{from, "'$from'", '"$from"'}.contains(raw)) {
      throw YamlSectionException(section, anchors: true);
    }
    final quote = raw.length > from.length ? raw[0] : '';
    return yaml.replaceRange(start, end, '$quote$to$quote');
  }
  return yaml;
}

// The tunnel's apps: those the edit takes out of a list go and those it
// adds are put after the others; a list the mode no longer has goes.
String _patchTunnelPackages(String yaml, RoutingModel was, RoutingModel now) {
  final from = _tunnelPackages(was);
  final to = _tunnelPackages(now);
  final apps = {for (final a in was.apps) a.packageName};
  var out = yaml;
  for (final (key, had, has) in [
    ('include-package', from.include, to.include),
    ('exclude-package', from.exclude, to.exclude),
  ]) {
    out = writingSection(out, 'tun', () {
      final list = _nodeAt(out, ['tun', key]);
      final editor = YamlEditor(out);
      if (has.isEmpty) {
        if (list == null) return out;
        editor.remove(['tun', key]);
        return editor.toString();
      }
      if (list is! YamlList) {
        return key == 'include-package'
            ? ProfileRulesDocument(out).withIncludedPackages(has)
            : ProfileRulesDocument(out).withExcludedPackages(has);
      }
      final file = [for (final p in list) '$p'];
      // An app of the profile the list no longer has goes; a package the
      // model does not know (another Flint's sentinel) stays.
      final gone = [
        for (final (i, p) in file.indexed)
          if ((had.contains(p) || apps.contains(p)) && !has.contains(p)) i,
      ];
      // Only what the edit puts in the list goes in: an app it does not
      // move in or out stays out, even with a route of its own.
      final added = [
        for (final p in has)
          if (!had.contains(p) && !file.contains(p)) p,
      ];
      // A list of the apps that enter the tunnel is never left empty: with
      // none listed Android would take every app; Flint alone is none.
      if (key == 'include-package' &&
          file.length == gone.length &&
          added.isEmpty) {
        added.add(routingOwnPackageSentinel);
      }
      if (gone.isEmpty && added.isEmpty) return out;
      for (final i in gone.reversed) {
        editor.remove(['tun', key, i]);
      }
      for (final p in added) {
        editor.appendToList(['tun', key], p);
      }
      return editor.toString();
    });
  }
  return out;
}

// [after] is the list at [path] of [yaml] as the edit leaves it, [before] as
// it was. Lines of [before] that [after] does not keep go; new ones go in
// after the kept line before them in [after]; a kept line whose order among
// the others changed moves likewise, as it is written. Every other line of
// the file stays as it is written.
String _patchList(
  String yaml,
  List<Object> path,
  List<_Line> before,
  List<_Line> after,
) {
  final rank = <int, int>{
    for (final (i, l) in before.indexed)
      if (l.at.isNotEmpty) l.at.first: i,
  };
  final kept = [
    for (final l in after)
      if (l.at.isNotEmpty) l,
  ];
  final stable = {
    for (final i in _increasing([for (final l in kept) rank[l.at.first]!]))
      kept[i].at.first,
  };
  final keeps = {
    for (final l in kept)
      if (stable.contains(l.at.first)) ...l.at,
  };
  final gone = {
    for (final l in before) ...l.at.where((i) => !keeps.contains(i)),
  };
  final node = _nodeAt(yaml, path);
  final values = [
    if (node is YamlList)
      for (final item in node) '$item',
  ];
  bool stays(_Line l) => l.at.isNotEmpty && stable.contains(l.at.first);

  // A changed line goes where it was while that is still between the lines
  // the model puts around it; otherwise next to the one before it.
  final inserts = <({int? after, int? instead, String text})>[];
  int? anchor;
  int? first;
  for (final (k, l) in after.indexed) {
    if (stays(l)) {
      anchor = l.at.last;
      first ??= l.at.first;
      continue;
    }
    final next = after.skip(k + 1).firstWhereOrNull(stays)?.at.first;
    final was = l.replaced;
    final instead =
        was != null && (anchor ?? -1) < was && (next == null || was < next)
        ? was
        : null;
    for (final text
        in l.at.isNotEmpty
            ? [for (final i in l.at) values[i]]
            : [?l.rule?.serialize()]) {
      inserts.add((after: anchor, instead: instead, text: text));
    }
  }
  if (gone.isEmpty && inserts.isEmpty) return yaml;
  return writingSection(yaml, path.first as String, () {
    if (node is! YamlList) {
      final editor = YamlEditor(yaml)
        ..update(path, [for (final i in inserts) i.text]);
      return unescapeNewSlashes(yaml, editor.toString());
    }
    final cut = _removeItems(yaml, path, node, gone);
    final left = [
      for (var i = 0; i < values.length; i++)
        if (!gone.contains(i)) i,
    ];
    final placed = [
      for (final i in inserts)
        (
          at: switch (i) {
            (instead: final int was, after: _, text: _) =>
              left.where((j) => j < was).length,
            (instead: null, after: null, text: _) =>
              left.where((j) => first != null && j < first).length,
            (instead: null, after: final int a, text: _) =>
              left.where((j) => j <= a).length,
          },
          text: i.text,
        ),
    ];
    // In order of place, those at one place in the order of [after].
    mergeSort(placed, compare: (a, b) => a.at - b.at);
    final editor = YamlEditor(cut);
    for (final (n, p) in placed.indexed) {
      editor.insertIntoList(path, p.at + n, p.text);
    }
    return unescapeNewSlashes(cut, editor.toString());
  });
}

// The positions in [ranks] of a longest run that rises.
List<int> _increasing(List<int> ranks) {
  final tails = <int>[];
  final back = List<int>.filled(ranks.length, -1);
  for (final (i, r) in ranks.indexed) {
    var lo = 0, hi = tails.length;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (ranks[tails[mid]] < r) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    if (lo > 0) back[i] = tails[lo - 1];
    lo == tails.length ? tails.add(i) : tails[lo] = i;
  }
  final out = <int>[];
  for (var i = tails.isEmpty ? -1 : tails.last; i != -1; i = back[i]) {
    out.add(i);
  }
  return out.reversed.toList();
}

// [yaml] without the items [gone] of [list], the list at [path]: where each
// stands on a line of its own the line is cut and the rest of the text is
// left exactly as it is.
String _removeItems(
  String yaml,
  List<Object> path,
  YamlList list,
  Set<int> gone,
) {
  if (gone.isEmpty) return yaml;
  final lines = yaml.split('\n');
  final at = {for (final i in gone) list.nodes[i].span.start.line};
  if (list.style != CollectionStyle.FLOW &&
      gone.length < list.length &&
      gone.every(
        (i) => list.nodes[i].span.end.line == list.nodes[i].span.start.line,
      ) &&
      at.every((i) => _listItem.hasMatch(lines[i]))) {
    final cut = [
      for (final (i, line) in lines.indexed)
        if (!at.contains(i)) line,
    ].join('\n');
    // Anything else the cut took (an anchor, another list) shows here.
    final want = yamlToDart(loadYaml(yaml));
    _setAt(want, path, [
      for (final (i, item) in list.indexed)
        if (!gone.contains(i)) yamlToDart(item),
    ]);
    try {
      if (const DeepCollectionEquality().equals(
        yamlToDart(loadYaml(cut)),
        want,
      )) {
        return cut;
      }
    } on YamlException {
      // Not cut cleanly: yaml_edit below.
    }
  }
  final editor = YamlEditor(yaml);
  for (final i in gone.sorted((a, b) => b - a)) {
    editor.remove([...path, i]);
  }
  return editor.toString();
}

final _listItem = RegExp(r'^\s*-\s');

void _setAt(Object? root, List<Object> path, Object? value) {
  var node = root;
  for (final key in path.take(path.length - 1)) {
    node = (node! as Map)[key];
  }
  (node! as Map)[path.last] = value;
}

Object? _nodeAt(String yaml, List<Object> path) {
  Object? node;
  try {
    node = loadYaml(yaml);
  } on YamlException {
    return null;
  }
  for (final key in path) {
    if (node is! YamlMap) return null;
    node = node[key];
  }
  return node;
}
