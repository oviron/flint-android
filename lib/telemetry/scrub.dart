// Takes what can name the user, their servers or their keys out of a text bound
// for a report: links of any scheme (share links included), e-mails, UUIDs, IP
// addresses, host names and long key-like tokens. Stack frames are never passed
// through it.
//
// The same rules, order and patterns as TelemetryScrubber.kt: native and Dart
// reports are cleaned alike. test/fixtures/telemetry_scrub_cases.json holds the
// cases both must pass. ASCII \w and \d and explicit whitespace only: Dart's \s
// is Unicode, Java's is not.

const _hex = '[0-9A-Fa-f]{1,4}';
const _v4 =
    r'(?:25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)(?:\.(?:25[0-5]|2[0-4]\d|1\d\d|[1-9]?\d)){3}';

// Package roots of the code that runs here: dotted lowercase names under them
// are code, not hosts.
const _codeRoots =
    r'java|javax|kotlin|kotlinx|android|androidx|dalvik|libcore|sun|jdk|'
    r'io\.flutter|io\.sentry|io\.github\.oviron|com\.android|com\.google\.android|org\.json';

// File extensions that are not top-level domains in practice.
const _fileExtensions =
    'kt|kts|java|class|dart|go|so|apk|aar|jar|dex|json|yaml|yml|txt|log|dat|mmdb|metadb|db|'
    'xml|html|js|png|jpg|webp|svg|proto|aidl|conf|ini|toml|lock|tmp|bin|gz|tar|pem|crt';

// Source files: `Main.kt:12` is a line, not a host with a port.
const _sourceExtensions =
    'kt|kts|java|dart|go|c|cc|cpp|h|m|mm|swift|js|ts|py|rs';

// Words that follow `lookup` or `-->` in errors and are not hosts.
const _notHosts =
    'failed|error|timeout|timed|is|was|of|for|on|in|to|the|a|an|localhost';

// Keys whose value is a secret, also inside longer keys (`obfs-password`,
// `server_key`).
const _secretKeys =
    'password|passwd|pass|pwd|secret|token|auth|authorization|key|private-key|public-key|'
    'psk|uuid|short-id|sid|obfs-password';

final _keyValue = RegExp(
  r'(?<![\w-])((?:[A-Za-z0-9]+[_-])*(?:'
  '$_secretKeys'
  r'''))("?[ \t]*[:=][ \t]*)("[^"\r\n]*"|'[^'\r\n]*'|[^ \t\r\n"',&;}\]]+)''',
  caseSensitive: false,
);

String _maskValue(Match m) {
  final value = m[3]!;
  final quote = value.startsWith('"') || value.startsWith("'") ? value[0] : '';
  return '${m[1]}${m[2]}$quote<secret>$quote';
}

final _rules = <(RegExp, String)>[
  (
    RegExp(
      r'''(?<![\w+.-])[A-Za-z][A-Za-z0-9+.-]*://[^ \t\r\n"'`<>(){}]*[^ \t\r\n"'`<>(){}.,;:!?]''',
    ),
    '<url>',
  ),
  (
    RegExp(
      r'(?<![\w.+-])[A-Za-z0-9._%+-]+@(?:[A-Za-z0-9-]+\.)+[A-Za-z]{2,}(?![\w-])',
    ),
    '<email>',
  ),
  (
    RegExp(
      r'(?<![\w-])[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}(?![\w-])',
    ),
    '<uuid>',
  ),
  (
    RegExp(
      r'(?<![\w:.])(?!::1?(?![\w:.%]))'
      '(?:(?:$_hex(?::$_hex){0,5})?::(?:$_hex:){0,4}$_v4'
      '|(?:$_hex:){7}$_hex'
      '|(?:$_hex(?::$_hex){0,6})?::(?:$_hex(?::$_hex){0,6})?)'
      r'(?:%[0-9A-Za-z_.-]+)?(?![\w:]|\.\d)',
    ),
    '<ip>',
  ),
  (
    RegExp(
      r'(?<![\w.])(?!127\.)(?!0\.0\.0\.0(?![\w.]))'
      '$_v4'
      r'(?![\w-]|\.\d)',
    ),
    '<ip>',
  ),
  // A dotted name with a port is a host even when it reads like code
  // (Office.example:443, also with a final dot); a source file and its
  // line (Main.kt:12) is not. ASCII classes only in these rules, so
  // Android's regex engine and Dart's agree.
  (
    RegExp(
      r'(?<![A-Za-z0-9_.@/\\$<-])(?=[A-Za-z0-9.-]*[A-Za-z])'
      r'(?:[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+[A-Za-z0-9-]{1,63}'
      r'(?<!\.(?:'
      '$_sourceExtensions'
      r'))\.?(?=:[0-9]{1,5}(?![0-9.]))',
    ),
    '<host>',
  ),
  // A name without dots where Go and Java put the host: after `dial tcp`,
  // `lookup`, `-->`, and in `resolve host "…"`. Not times, loopback
  // addresses or the words that follow `lookup` in errors.
  (
    RegExp(
      r'(?<=(?:^|[^A-Za-z0-9_])(?:dial (?:tcp|udp)[46]?|lookup|-->) {1,4}|resolve host ")'
      r'(?![<\[])(?!(?:'
      '$_notHosts'
      r')(?![A-Za-z0-9._-]))(?=[A-Za-z0-9._-]*[A-Za-z])'
      r'[A-Za-z0-9][A-Za-z0-9._-]{0,252}(?=[:\s,"]|$)',
    ),
    '<host>',
  ),
  // Names of proxies and groups in the core's lines: `dial <proxy> (match …)`,
  // `] dial <proxy> <source> --> …`, and the chain after `match <rule> using`.
  (RegExp(r'(?<=(?:^|[^A-Za-z0-9_])dial ).{1,128}?(?= \(match )'), '<name>'),
  (
    RegExp(r'(?<=\] dial )(?!<name>)[^(\r\n]{1,128}?(?= [^ \t\r\n]+ --> )'),
    '<name>',
  ),
  (RegExp(r'(?<= match [^ \t\r\n]{1,128} using )[^\r\n]{1,256}'), '<name>'),
  (
    RegExp(
      r'(?<![\w.@/\\$-])(?!(?:'
      '$_codeRoots'
      r')\.)'
      r'(?![A-Za-z0-9.-]*[a-z][A-Z])'
      r'(?![A-Z][a-z0-9-]*(?:\.[a-z0-9-]+)+(?![A-Za-z0-9$-]|\.[A-Za-z0-9-]))'
      r'(?:[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+[A-Za-z]{2,63}'
      r'(?<!\.(?:'
      '$_fileExtensions'
      r'))(?![\w$(-]|\.[\w-])',
    ),
    '<host>',
  ),
  (
    RegExp(
      r'(?<![\w+/-])(?=[A-Za-z0-9+/_=-]*\d)(?=[A-Za-z0-9+/_=-]*[A-Za-z])'
      r'[A-Za-z0-9+_-][A-Za-z0-9+/_-]{31,}={0,2}(?![\w+/=-])',
    ),
    '<secret>',
  ),
];

/// [text] with links, e-mails, UUIDs, addresses, hosts and key-like strings
/// replaced by placeholders.
String scrubText(String text) {
  // Links first, so a link's own `?key=` stays inside its placeholder.
  final links = text.replaceAll(_rules.first.$1, _rules.first.$2);
  return _rules
      .skip(1)
      .fold(
        links.replaceAllMapped(_keyValue, _maskValue),
        (acc, rule) => acc.replaceAll(rule.$1, rule.$2),
      );
}

/// A failed start as a fixed code for statistics: the text itself, which may
/// name servers, is never sent.
String startErrorKind(String error) {
  final e = error.toLowerCase();
  bool any(List<String> words) => words.any(e.contains);
  if (any(['permission', 'prepare', 'consent', 'denied'])) return 'permission';
  if (any(['always-on', 'always on', 'lockdown', 'another vpn'])) {
    return 'other_vpn';
  }
  if (any(['timeout', 'timed out'])) return 'timeout';
  if (any(['tun', 'establish', 'file descriptor'])) return 'tun';
  if (any(['config', 'yaml', 'parse', 'profile'])) return 'config';
  if (any(['core', 'library', 'load', 'jni'])) return 'core';
  return 'other';
}
