import 'dart:convert';
import 'dart:typed_data';

import 'package:flint/common/task.dart';
import 'package:flint/common/utils.dart';
import 'package:flint/ingest/normalize.dart';
import 'package:flint/ingest/synthesize.dart';
import 'package:flint/profile_routing/routing_model.dart';

// Subscription display name + provider key, derived without a second fetch:
// profile-title (plain or `base64:`) -> Content-Disposition filename -> URL host
// -> 'sub'. Also the per-remark slug prefix, so it must be key-safe; normalized
// per candidate so a title with no letter/digit (emoji, separator) falls through
// instead of collapsing everything to 'sub'.
String deriveSubscriptionName({
  String? profileTitle,
  String? dispositionFilename,
  required String url,
}) {
  final candidates = [
    decodeProfileTitle(profileTitle),
    dispositionTitle(dispositionFilename),
    Uri.tryParse(url)?.host,
  ];
  for (final raw in candidates) {
    final key = normalizeSubKey(raw ?? '');
    if (key != null) return key;
  }
  return 'sub';
}

// The name a provider gives its subscription, read as the desktop app reads
// it: Profile-Title, else the Content-Disposition filename; null when neither
// gives one.
String? subscriptionTitle({String? profileTitle, String? disposition}) =>
    decodeProfileTitle(profileTitle) ??
    dispositionTitle(utils.getFileNameForDisposition(disposition));

// The label a subscription profile has after a download. A label of the
// person's stays; an empty one, or the raw filename older builds took as the
// name ("Home.yaml"), gives way to the provider's [subscriptionTitle].
String subscriptionLabel(
  String label, {
  String? profileTitle,
  String? disposition,
}) {
  final title = subscriptionTitle(
    profileTitle: profileTitle,
    disposition: disposition,
  );
  if (title == null) return label;
  final current = label.trim();
  if (current.isEmpty) return title;
  final oldAutoName = utils.getFileNameForDisposition(disposition)?.trim();
  return current == oldAutoName ? title : label;
}

// Profile-Title: plain, or `base64:` (any case) and UTF-8; null when it is
// missing, malformed or gives no usable name.
String? decodeProfileTitle(String? v) {
  final raw = v?.trim() ?? '';
  if (raw.isEmpty) return null;
  const marker = 'base64:';
  if (!raw.toLowerCase().startsWith(marker)) return _cleanTitle(raw);
  try {
    final encoded = raw
        .substring(marker.length)
        .trim()
        .replaceFirst(RegExp(r'=+$'), '');
    return _cleanTitle(utf8.decode(base64.decode(base64.normalize(encoded))));
  } on FormatException {
    return null; // malformed base64: marker -> fall through to filename/host
  }
}

// A Content-Disposition filename as a name: no folder, no config extension.
String? dispositionTitle(String? filename) => _cleanTitle(
  (filename ?? '')
      .split(RegExp(r'[/\\]'))
      .last
      .trim()
      .replaceFirst(
        RegExp(r'\.(ya?ml|txt|json|conf)$', caseSensitive: false),
        '',
      ),
);

// Trimmed, at most 100 characters; null when empty or holding a control
// character or bytes that were not UTF-8 (U+FFFD).
String? _cleanTitle(String s) {
  final t = s.trim();
  if (t.isEmpty || t.contains(RegExp(r'[\p{Cc}�]', unicode: true))) {
    return null;
  }
  final runes = t.runes;
  return runes.length > 100 ? String.fromCharCodes(runes.take(100)).trim() : t;
}

// Case-preserving key: letters/digits kept, every other run -> '-', edge '-'
// trimmed; null when nothing usable remains. Distinct from _slug (lowercases);
// RegExp.escape at xray_json covers residual punctuation in the slug filter.
String? normalizeSubKey(String raw) {
  final s = raw
      .trim()
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return s.isEmpty ? null : s;
}

// Full-tunnel routing overlay via the same RoutingModel writer as the edit path
// (docs II.9), so paste-and-go and edit never drift. Every app enters the
// tunnel: the model's default mode, whitelist, would keep Flint alone in it.
String applyQuickStartRouting(String envelopeYaml) => const RoutingModel(
  exitGroup: quickStartExitGroup,
  lists: [],
  scenarios: [],
  apps: [],
  defaultRoute: toVpn,
  tunnelMode: TunnelMode.all,
).patchOnto(envelopeYaml);

// Converts what a non-clash artifact normalized to into hardened config bytes,
// or null when it yields no proxies. One owner for the import switch: normalize
// decides the format, synthesize builds the envelope.
Future<Uint8List?> artifactToConfigBytes(Normalized normalized) async {
  if (normalized.proxies.isEmpty) return null;
  final envelope = await encodeYamlTask(synthesize(normalized));
  return Uint8List.fromList(utf8.encode(applyQuickStartRouting(envelope)));
}
