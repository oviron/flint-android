package io.github.oviron.flint.common.telemetry

// Takes what can name the user, their servers or their keys out of a text bound
// for a crash report: links of any scheme (share links included), values of
// credential keys (password: …, "uuid":"…"), e-mails, UUIDs, IP addresses,
// host names and long key-like tokens. Stack frames are never passed through
// it, only messages and the like.
//
// The Dart scrubber runs the same rules, in the same order, with the same
// patterns; test/fixtures/telemetry_scrub_cases.json holds the cases both must
// pass. The patterns keep to what Java and Dart regexes read alike: ASCII \w and
// \d, explicit whitespace, bounded lookbehind; only the key/value rule ignores
// case (RegexOption.IGNORE_CASE here, caseSensitive: false in Dart).
//
// Kept on purpose: loopback and unspecified addresses (127.x, 0.0.0.0, ::1, ::),
// ports and other numbers, absolute paths, and dotted names that read as code
// (see the host rule). A host written as Type.member (Example.com) is kept too.
object TelemetryScrubber {
    private const val HEX = "[0-9A-Fa-f]{1,4}"
    private const val V4 =
        "(?:25[0-5]|2[0-4]\\d|1\\d\\d|[1-9]?\\d)(?:\\.(?:25[0-5]|2[0-4]\\d|1\\d\\d|[1-9]?\\d)){3}"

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
    // Source files: `Main.kt:12` is a line, not a host with a port.
    private const val SOURCE_EXTENSIONS = "kt|kts|java|dart|go|c|cc|cpp|h|m|mm|swift|js|ts|py|rs"

    // Words that follow `lookup` or `-->` in errors and are not hosts.
    private const val NOT_HOSTS = "failed|error|timeout|timed|is|was|of|for|on|in|to|the|a|an|localhost"

    private const val SECRET_KEYS =
        "password|passwd|pass|pwd|secret|token|auth|authorization|key|private-key|public-key|" +
            "psk|uuid|short-id|sid|obfs-password"

    // `key: value`, `key=value`, `"key":"value"`; case-insensitive. The key, the
    // separator and the quotes stay, the value goes.
    private val keyValue = Regex(
        "(?<![\\w-])((?:[A-Za-z0-9]+[_-])*(?:$SECRET_KEYS))(\"?[ \\t]*[:=][ \\t]*)" +
            "(\"[^\"\\r\\n]*\"|'[^'\\r\\n]*'|[^ \\t\\r\\n\"',&;}\\]]+)",
        RegexOption.IGNORE_CASE,
    )

    private fun maskValue(match: MatchResult): String {
        val (key, separator, value) = match.destructured
        val quote = value.first().takeIf { it == '"' || it == '\'' }?.toString().orEmpty()
        return "$key$separator$quote<secret>$quote"
    }

    private fun rule(pattern: Regex, placeholder: String): (String) -> String = { pattern.replace(it, placeholder) }

    private val rules: List<(String) -> String> = listOf(
        // scheme://anything up to a space, quote or bracket; trailing punctuation stays outside.
        rule(Regex("(?<![\\w+.-])[A-Za-z][A-Za-z0-9+.-]*://[^ \\t\\r\\n\"'`<>(){}]*[^ \\t\\r\\n\"'`<>(){}.,;:!?]"), "<url>"),
        { text -> keyValue.replace(text, ::maskValue) },
        rule(Regex("(?<![\\w.+-])[A-Za-z0-9._%+-]+@(?:[A-Za-z0-9-]+\\.)+[A-Za-z]{2,}(?![\\w-])"), "<email>"),
        rule(Regex("(?<![\\w-])[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}(?![\\w-])"), "<uuid>"),
        // IPv6: with an IPv4 tail, in full, or shortened with ::; an optional zone.
        rule(
            Regex(
                "(?<![\\w:.])(?!::1?(?![\\w:.%]))" +
                    "(?:(?:$HEX(?::$HEX){0,5})?::(?:$HEX:){0,4}$V4" +
                    "|(?:$HEX:){7}$HEX" +
                    "|(?:$HEX(?::$HEX){0,6})?::(?:$HEX(?::$HEX){0,6})?)" +
                    "(?:%[0-9A-Za-z_.-]+)?(?![\\w:]|\\.\\d)",
            ),
            "<ip>",
        ),
        rule(Regex("(?<![\\w.])(?!127\\.)(?!0\\.0\\.0\\.0(?![\\w.]))$V4(?![\\w-]|\\.\\d)"), "<ip>"),
        // A dotted name with a port is a host even when it reads like code
        // (Office.example:443, also with a final dot); a source file and its
        // line (Main.kt:12) is not. ASCII classes only in these rules, so
        // Android's regex engine and Dart's agree.
        rule(
            Regex(
                "(?<![A-Za-z0-9_.@/\\\\$<-])(?=[A-Za-z0-9.-]*[A-Za-z])" +
                    "(?:[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?\\.)+[A-Za-z0-9-]{1,63}" +
                    "(?<!\\.(?:$SOURCE_EXTENSIONS))\\.?(?=:[0-9]{1,5}(?![0-9.]))",
            ),
            "<host>",
        ),
        // A name without dots where Go and Java put the host: after `dial tcp`,
        // `lookup`, `-->`, and in `resolve host "…"`. Not times, loopback
        // addresses or the words that follow `lookup` in errors.
        rule(
            Regex(
                "(?<=(?:^|[^A-Za-z0-9_])(?:dial (?:tcp|udp)[46]?|lookup|-->) {1,4}|resolve host \")" +
                    "(?![<\\[])(?!(?:$NOT_HOSTS)(?![A-Za-z0-9._-]))(?=[A-Za-z0-9._-]*[A-Za-z])" +
                    "[A-Za-z0-9][A-Za-z0-9._-]{0,252}(?=[:\\s,\"]|$)",
            ),
            "<host>",
        ),
        // Names of proxies and groups in the core's lines: `dial <proxy> (match …)`,
        // `] dial <proxy> <source> --> …`, and the chain after `match <rule> using`.
        rule(Regex("(?<=(?:^|[^A-Za-z0-9_])dial ).{1,128}?(?= \\(match )"), "<name>"),
        rule(Regex("(?<=\\] dial )(?!<name>)[^(\\r\\n]{1,128}?(?= [^ \\t\\r\\n]+ --> )"), "<name>"),
        rule(Regex("(?<= match [^ \\t\\r\\n]{1,128} using )[^\\r\\n]{1,256}"), "<name>"),
        // Dotted names. Not hosts: names under a code root, names with a
        // lower-then-upper letter anywhere (MainActivity, getName), Type.member
        // (a capitalised first label, then lowercase ones: Clash.load,
        // String.format), names ending in a file extension, and calls (`name(`).
        rule(
            Regex(
                "(?<![\\w.@/\\\\$-])(?!(?:$CODE_ROOTS)\\.)" +
                    "(?![A-Za-z0-9.-]*[a-z][A-Z])" +
                    "(?![A-Z][a-z0-9-]*(?:\\.[a-z0-9-]+)+(?![A-Za-z0-9$-]|\\.[A-Za-z0-9-]))" +
                    "(?:[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?\\.)+[A-Za-z]{2,63}" +
                    "(?<!\\.(?:$FILE_EXTENSIONS))(?![\\w$(-]|\\.[\\w-])",
            ),
            "<host>",
        ),
        // 32+ characters of base64/hex/url-safe text with a digit and a letter in it.
        // It cannot start at a slash, so absolute paths are left alone.
        rule(
            Regex(
                "(?<![\\w+/-])(?=[A-Za-z0-9+/_=-]*\\d)(?=[A-Za-z0-9+/_=-]*[A-Za-z])" +
                    "[A-Za-z0-9+_-][A-Za-z0-9+/_-]{31,}={0,2}(?![\\w+/=-])",
            ),
            "<secret>",
        ),
    )

    fun scrub(text: String): String = rules.fold(text) { acc, rule -> rule(acc) }
}
