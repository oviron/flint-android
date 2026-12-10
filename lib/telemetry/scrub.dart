// Takes what can name the user, their servers or their keys out of a text bound
// for a report: links of any scheme (share links included), e-mails, UUIDs, IP
// addresses, host names and long key-like tokens. Stack frames are never passed
// through it.
//
// The same rules, order and patterns as TelemetryScrubber.kt: native and Dart
// reports are cleaned alike. test/fixtures/telemetry_scrub_cases.json holds the
// cases both must pass. Explicit ASCII classes only (no \w, \d, \s, \b or .)
// and no case-insensitive flag, so Android's ICU and Dart read them alike.

const _hex = '[0-9A-Fa-f]{1,4}';
const _v4 =
    r'(?:25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9]?[0-9])(?:\.(?:25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9]?[0-9])){3}';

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
// Extensions that are also top-level domains (.rs, .cc, .py) are not here.
const _sourceExtensions = 'kt|kts|java|dart|go|c|cpp|h|m|swift|js|ts';

// A rule's payload or a destination inside a lookbehind, which must be
// bounded: 512 is far beyond what the core writes, so ICU counting code points
// and Dart counting UTF-16 units never reach it.
const _token = r'[^\x00-\x20\x7F]{1,512}';

// Words that follow `lookup` in errors and are not hosts.
const _notHosts =
    'failed|error|timeout|timed|is|was|of|for|on|in|to|the|a|an|localhost';

// Keys whose value is a secret, also inside longer keys (`obfs-password`,
// `server_key`).
const _secretKeys =
    'password|passwd|pass|pwd|secret|token|auth|authorization|key|private-key|public-key|'
    'psk|uuid|short-id|sid|obfs-password';

// `key` → `[kK][eE][yY]`: Android's ICU folds case over all of Unicode (the
// Kelvin sign is a K), Dart does not, so neither is asked to.
String _anyCase(String pattern) => pattern.replaceAllMapped(
  RegExp('[a-z]'),
  (m) => '[${m[0]}${m[0]!.toUpperCase()}]',
);

final _keyValue = RegExp(
  r'(?<![A-Za-z0-9_-])((?:[A-Za-z0-9]+[_-])*(?:'
  '${_anyCase(_secretKeys)}'
  r'''))("?[ \t]*[:=][ \t]*)("[^"\r\n]*"|'[^'\r\n]*'|[^ \t\r\n"',&;}\]]+)''',
);

String _maskValue(Match m) {
  final value = m[3]!;
  final quote = value.startsWith('"') || value.startsWith("'") ? value[0] : '';
  return '${m[1]}${m[2]}$quote<secret>$quote';
}

final _rules = <(RegExp, String)>[
  (
    RegExp(
      r'''(?<![A-Za-z0-9_+.-])[A-Za-z][A-Za-z0-9+.-]*://[^ \t\r\n"'`<>(){}]*[^ \t\r\n"'`<>(){}.,;:!?]''',
    ),
    '<url>',
  ),
  (
    RegExp(
      r'(?<![A-Za-z0-9_.+-])[A-Za-z0-9._%+-]+@(?:[A-Za-z0-9-]+\.)+[A-Za-z]{2,}(?![A-Za-z0-9_-])',
    ),
    '<email>',
  ),
  (
    RegExp(
      r'(?<![A-Za-z0-9_-])[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}(?![A-Za-z0-9_-])',
    ),
    '<uuid>',
  ),
  (
    RegExp(
      r'(?<![A-Za-z0-9_:.])(?!::1?(?![A-Za-z0-9_:.%]))'
      '(?:(?:$_hex(?::$_hex){0,5})?::(?:$_hex:){0,4}$_v4'
      '|(?:$_hex:){7}$_hex'
      '|(?:$_hex(?::$_hex){0,6})?::(?:$_hex(?::$_hex){0,6})?)'
      r'(?:%[0-9A-Za-z_.-]+)?(?![A-Za-z0-9_:]|\.[0-9])',
    ),
    '<ip>',
  ),
  (
    RegExp(
      r'(?<![A-Za-z0-9_.])(?!127\.)(?!0\.0\.0\.0(?![A-Za-z0-9_.]))'
      '$_v4'
      r'(?![A-Za-z0-9_-]|\.[0-9])',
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
      r'(?:\.|(?<!\.(?:'
      '$_sourceExtensions'
      r')))(?=:[0-9]{1,5}(?![0-9.]))',
    ),
    '<host>',
  ),
  // A name without dots where Go and Java put the host: after `dial tcp`
  // and `lookup` (not the words that follow `lookup` in errors), after `-->`
  // when a port follows, and in `resolve host "…"`. Not times or addresses
  // already replaced. A non-ASCII letter does not end the name.
  (
    RegExp(
      r'(?<=(?:^|[^A-Za-z0-9_])(?:dial (?:tcp|udp)[46]?|lookup) {1,4})'
      r'(?![<\[])(?!(?:'
      '$_notHosts'
      r')(?![A-Za-z0-9._\[(-]|[^\x00-\x7F]))'
      r'(?=(?:[A-Za-z0-9._-]|[^\x00-\x7F])*[A-Za-z])'
      r'[A-Za-z0-9](?:[A-Za-z0-9._-]|[^\x00-\x7F])*(?![A-Za-z0-9._\[(-]|[^\x00-\x7F])',
    ),
    '<host>',
  ),
  (
    RegExp(
      r'(?<=(?:^|[^A-Za-z0-9_])--> {1,4})(?![<\[])(?=[A-Za-z0-9._-]*[A-Za-z])'
      r'[A-Za-z0-9][A-Za-z0-9._-]{0,252}(?=:[0-9])',
    ),
    '<host>',
  ),
  (RegExp(r'(?<=resolve host ")(?![<\[])[^"\r\n]{1,253}(?=")'), '<host>'),
  // Names of proxies and groups in the core's lines: `dial <proxy> (match …)`,
  // `] dial <proxy> <source>[(app, uid=…)] --> …`, and the chain after
  // `match <rule> using`, `doesn't match any rule using` and `--> <dst>:<port>
  // using`. No length limits outside lookbehinds: ICU counts code points, Dart
  // UTF-16 units.
  (
    RegExp(
      r'(?<=(?:^|[^A-Za-z0-9_])dial )(?!(?:tcp|udp)[46]?[ :])[^\r\n]+?(?= \(match )',
    ),
    '<name>',
  ),
  (
    RegExp(
      r'(?<=\] dial )(?!<name>)[^\r\n]+?'
      r'(?= [^ \t\r\n(]+(?:\([^)\r\n]{0,256}\))? --> )',
    ),
    '<name>',
  ),
  (
    RegExp(
      "(?<=(?: match $_token| doesn't match any rule|--> $_token:[0-9]{1,5}) using )"
      r'[^\r\n]+',
    ),
    '<name>',
  ),
  (
    RegExp(
      r'(?<![A-Za-z0-9_.@/\\$-])(?!(?:'
      '$_codeRoots'
      r')\.)'
      r'(?![A-Za-z0-9.-]*[a-z][A-Z])'
      r'(?![A-Z][a-z0-9-]*(?:\.[a-z0-9-]+)+(?![A-Za-z0-9$-]|\.[A-Za-z0-9-]))'
      r'(?:[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?\.)+[A-Za-z]{2,63}'
      r'(?<!\.(?:'
      '$_fileExtensions'
      r'))(?![A-Za-z0-9_$(-]|\.[A-Za-z0-9_-])',
    ),
    '<host>',
  ),
  (
    RegExp(
      r'(?<![A-Za-z0-9_+/-])(?=[A-Za-z0-9+/_=-]*[0-9])(?=[A-Za-z0-9+/_=-]*[A-Za-z])'
      r'[A-Za-z0-9+_-][A-Za-z0-9+/_-]{31,}={0,2}(?![A-Za-z0-9_+/=-])',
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
