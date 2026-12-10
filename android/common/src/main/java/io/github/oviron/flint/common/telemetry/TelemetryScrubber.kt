package io.github.oviron.flint.common.telemetry

// Takes what can name the user, their servers or their keys out of a text bound
// for a crash report: links of any scheme (share links included), values of
// credential keys (password: …, "uuid":"…"), e-mails, UUIDs, IP addresses,
// host names and long key-like tokens. Stack frames are never passed through
// it, only messages and the like.
//
// The Dart scrubber runs the same rules, in the same order, with the same
// patterns; test/fixtures/telemetry_scrub_cases.json holds the cases both must
// pass. The patterns keep to what Android's ICU and Dart read alike: explicit
// ASCII classes (no \w, \d, \s, \b or .), bounded lookbehind, and no
// case-insensitive flag: the key/value rule spells both cases out (anyCase).
//
// Kept on purpose: loopback and unspecified addresses (127.x, 0.0.0.0, ::1, ::),
// ports and other numbers, absolute paths, and dotted names that read as code
// (see the host rule). A host written as Type.member (Example.com) is kept too.
object TelemetryScrubber {
    private const val HEX = "[0-9A-Fa-f]{1,4}"
    private const val V4 =
        "(?:25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9]?[0-9])(?:\\.(?:25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9]?[0-9])){3}"

    // Package roots of the code that runs here: dotted lowercase names under
    // them are code (io.github.oviron.flint.dev), not hosts.
    private const val CODE_ROOTS =
        "java|javax|kotlin|kotlinx|android|androidx|dalvik|libcore|sun|jdk|" +
            "io\\.flutter|io\\.sentry|io\\.github\\.oviron|com\\.android|com\\.google\\.android|org\\.json"

    // File extensions that are not top-level domains in practice; .so stays a
    // file (libclash.so) although it is also a country's domain.
    private const val FILE_EXTENSIONS =
        "kt|kts|java|class|dart|go|so|apk|aar|jar|dex|json|yaml|yml|txt|log|dat|mmdb|metadb|db|" +
            "xml|html|js|png|jpg|webp|svg|proto|aidl|conf|ini|toml|lock|tmp|bin|gz|tar|pem|crt"

    // Keys whose value is a credential, alone or after a word and a - or _
    // (obfs-password, api_key, access-token).
    // Source files: `Main.kt:12` is a line, not a host with a port. Extensions
    // that are also top-level domains (.rs, .cc, .py) are not here.
    private const val SOURCE_EXTENSIONS = "kt|kts|java|dart|go|c|cpp|h|m|swift|js|ts"

    // A rule's payload or a destination inside a lookbehind, which must be
    // bounded: 512 is far beyond what the core writes, so ICU counting code
    // points and Dart counting UTF-16 units never reach it.
    private const val TOKEN = "[^\\x00-\\x20\\x7F]{1,512}"

    // Words that follow `lookup` in errors and are not hosts.
    private const val NOT_HOSTS = "failed|error|timeout|timed|is|was|of|for|on|in|to|the|a|an|localhost"

    private const val SECRET_KEYS =
        "password|passwd|pass|pwd|secret|token|auth|authorization|key|private-key|public-key|" +
            "psk|uuid|short-id|sid|obfs-password"

    // `key: value`, `key=value`, `"key":"value"`; case-insensitive. The key, the
    // separator and the quotes stay, the value goes.
    private val keyValue = Regex(
        "(?<![A-Za-z0-9_-])((?:[A-Za-z0-9]+[_-])*(?:${anyCase(SECRET_KEYS)}))(\"?[ \\t]*[:=][ \\t]*)" +
            "(\"[^\"\\r\\n]*\"|'[^'\\r\\n]*'|[^ \\t\\r\\n\"',&;}\\]]+)",
    )

    // `key` → `[kK][eE][yY]`: ICU folds case over all of Unicode (the Kelvin
    // sign is a K), Dart does not, so neither is asked to.
    private fun anyCase(pattern: String): String =
        pattern.replace(Regex("[a-z]")) { "[${it.value}${it.value.uppercase()}]" }

    private fun maskValue(match: MatchResult): String {
        val (key, separator, value) = match.destructured
        val quote = value.first().takeIf { it == '"' || it == '\'' }?.toString().orEmpty()
        return "$key$separator$quote<secret>$quote"
    }

    private fun rule(pattern: Regex, placeholder: String): (String) -> String = { pattern.replace(it, placeholder) }

    private val rules: List<(String) -> String> = listOf(
        // scheme://anything up to a space, quote or bracket; trailing punctuation stays outside.
        rule(Regex("(?<![A-Za-z0-9_+.-])[A-Za-z][A-Za-z0-9+.-]*://[^ \\t\\r\\n\"'`<>(){}]*[^ \\t\\r\\n\"'`<>(){}.,;:!?]"), "<url>"),
        { text -> keyValue.replace(text, ::maskValue) },
        rule(Regex("(?<![A-Za-z0-9_.+-])[A-Za-z0-9._%+-]+@(?:[A-Za-z0-9-]+\\.)+[A-Za-z]{2,}(?![A-Za-z0-9_-])"), "<email>"),
        rule(
            Regex(
                "(?<![A-Za-z0-9_-])[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}" +
                    "(?![A-Za-z0-9_-])",
            ),
            "<uuid>",
        ),
        // IPv6: with an IPv4 tail, in full, or shortened with ::; an optional zone.
        rule(
            Regex(
                "(?<![A-Za-z0-9_:.])(?!::1?(?![A-Za-z0-9_:.%]))" +
                    "(?:(?:$HEX(?::$HEX){0,5})?::(?:$HEX:){0,4}$V4" +
                    "|(?:$HEX:){7}$HEX" +
                    "|(?:$HEX(?::$HEX){0,6})?::(?:$HEX(?::$HEX){0,6})?)" +
                    "(?:%[0-9A-Za-z_.-]+)?(?![A-Za-z0-9_:]|\\.[0-9])",
            ),
            "<ip>",
        ),
        rule(Regex("(?<![A-Za-z0-9_.])(?!127\\.)(?!0\\.0\\.0\\.0(?![A-Za-z0-9_.]))$V4(?![A-Za-z0-9_-]|\\.[0-9])"), "<ip>"),
        // A dotted name with a port is a host even when it reads like code
        // (Office.example:443, also with a final dot); a source file and its
        // line (Main.kt:12) is not. ASCII classes only in these rules, so
        // Android's regex engine and Dart's agree.
        rule(
            Regex(
                "(?<![A-Za-z0-9_.@/\\\\$<-])(?=[A-Za-z0-9.-]*[A-Za-z])" +
                    "(?:[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?\\.)+[A-Za-z0-9-]{1,63}" +
                    "(?:\\.|(?<!\\.(?:$SOURCE_EXTENSIONS)))(?=:[0-9]{1,5}(?![0-9.]))",
            ),
            "<host>",
        ),
        // A name without dots where Go and Java put the host: after `dial tcp`
        // and `lookup` (not the words that follow `lookup` in errors), after
        // `-->` when a port follows, and in `resolve host "…"`. Not times or
        // addresses already replaced. A non-ASCII letter does not end the name.
        rule(
            Regex(
                "(?<=(?:^|[^A-Za-z0-9_])(?:dial (?:tcp|udp)[46]?|lookup) {1,4})" +
                    "(?![<\\[])(?!(?:$NOT_HOSTS)(?![A-Za-z0-9._\\[(-]|[^\\x00-\\x7F]))" +
                    "(?=(?:[A-Za-z0-9._-]|[^\\x00-\\x7F])*[A-Za-z])" +
                    "[A-Za-z0-9](?:[A-Za-z0-9._-]|[^\\x00-\\x7F])*(?![A-Za-z0-9._\\[(-]|[^\\x00-\\x7F])",
            ),
            "<host>",
        ),
        rule(
            Regex(
                "(?<=(?:^|[^A-Za-z0-9_])--> {1,4})(?![<\\[])(?=[A-Za-z0-9._-]*[A-Za-z])" +
                    "[A-Za-z0-9][A-Za-z0-9._-]{0,252}(?=:[0-9])",
            ),
            "<host>",
        ),
        rule(Regex("(?<=resolve host \")(?![<\\[])[^\"\\r\\n]{1,253}(?=\")"), "<host>"),
        // Names of proxies and groups in the core's lines: `dial <proxy> (match …)`,
        // `] dial <proxy> <source>[(app, uid=…)] --> …`, and the chain after
        // `match <rule> using`, `doesn't match any rule using` and `--> <dst>:<port> using`.
        // No length limits outside lookbehinds: ICU counts code points, Dart UTF-16 units.
        rule(
            Regex("(?<=(?:^|[^A-Za-z0-9_])dial )(?!(?:tcp|udp)[46]?[ :])[^\\r\\n]+?(?= \\(match )"),
            "<name>",
        ),
        rule(
            Regex(
                "(?<=\\] dial )(?!<name>)[^\\r\\n]+?" +
                    "(?= [^ \\t\\r\\n(]+(?:\\([^)\\r\\n]{0,256}\\))? --> )",
            ),
            "<name>",
        ),
        rule(
            Regex(
                "(?<=(?: match $TOKEN| doesn't match any rule|--> $TOKEN:[0-9]{1,5}) using )[^\\r\\n]+",
            ),
            "<name>",
        ),
        // Dotted names. Not hosts: names under a code root, names with a
        // lower-then-upper letter anywhere (MainActivity, getName), Type.member
        // (a capitalised first label, then lowercase ones: Clash.load,
        // String.format), names ending in a file extension, and calls (`name(`).
        rule(
            Regex(
                "(?<![A-Za-z0-9_.@/\\\\$-])(?!(?:$CODE_ROOTS)\\.)" +
                    "(?![A-Za-z0-9.-]*[a-z][A-Z])" +
                    "(?![A-Z][a-z0-9-]*(?:\\.[a-z0-9-]+)+(?![A-Za-z0-9$-]|\\.[A-Za-z0-9-]))" +
                    "(?:[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?\\.)+[A-Za-z]{2,63}" +
                    "(?<!\\.(?:$FILE_EXTENSIONS))(?![A-Za-z0-9_$(-]|\\.[A-Za-z0-9_-])",
            ),
            "<host>",
        ),
        // 32+ characters of base64/hex/url-safe text with a digit and a letter in it.
        // It cannot start at a slash, so absolute paths are left alone.
        rule(
            Regex(
                "(?<![A-Za-z0-9_+/-])(?=[A-Za-z0-9+/_=-]*[0-9])(?=[A-Za-z0-9+/_=-]*[A-Za-z])" +
                    "[A-Za-z0-9+_-][A-Za-z0-9+/_-]{31,}={0,2}(?![A-Za-z0-9_+/=-])",
            ),
            "<secret>",
        ),
    )

    fun scrub(text: String): String = rules.fold(text) { acc, rule -> rule(acc) }
}
