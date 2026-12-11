# Subscription and link ingestion

Every way of adding servers (a new profile, or servers added to an existing
routing profile) goes through the one pipeline in `lib/ingest/`. The entry
points differ only in whether a fetch runs first and in how the result is
stored.

| Stage | Where | What it does |
|---|---|---|
| 0. Resolve | `registry.dart` resolvers | Rewrites a launcher or wrapper link to a concrete subscription URL or inline body. Returns nothing for ordinary input. |
| 1. Fetch | `registry.dart` fetch strategy, `init.dart` | Downloads the body and reads subscription metadata (`subscription-userinfo`, `profile-title`, update interval) from the response headers. |
| 2. Detect and convert | `normalize.dart` | One `normalize(text)` turns any supported format into proxies, optional groups, a count of skipped entries and the reasons they were refused. |
| 3. Materialize | `synthesize.dart` | Writes the result as a local file the core loads, or injects it into an existing profile. |

`normalize` tries formats in order and does not guess from file names:

1. a known `scheme://` share link, or a list of them;
2. JSON: Xray JSON (array or object), SIP008, sing-box;
3. YAML with `proxies:` or a full Clash config (passed through as it is);
4. base64, decoded and tried again.

An entry the importer does not understand is refused with the reason and
counted, never dropped silently.

Wrapper-specific behaviour (such as the Happ launcher page and its second
fetch with a different identity) lives in `lib/ingest/happ/` and plugs in
through the two registries. Removing it leaves every other format working.
