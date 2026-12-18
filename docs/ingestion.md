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
| 3. Materialize | `synthesize.dart`, the caller | `synthesize` builds a config around the proxies; the caller saves it as a profile, adds the proxies to an existing one, or writes them as a provider file (`subscription_materializer.dart`). |

`normalize` tries formats in order and does not guess from file names:

1. a known `scheme://` share link, or a list of them;
2. JSON: Xray JSON (array or object), SIP008, sing-box;
3. node-only Clash YAML (`proxies:` without `proxy-groups`, `rules`, `proxy-providers`, or custom routing keys);
4. base64, decoded and tried again.

A full Clash YAML document (carrying `proxy-groups`, `rules`, `proxy-providers`, or custom routing keys) is not normalized: `normalize` returns nothing for it, and the caller, which checks `isClashDocument`, passes it to the core as it is. An empty `proxies: []` node-only payload is rejected with a clear "no servers" error on import, paste, or subscription update.

An entry the importer does not understand is refused with the reason and
counted, never dropped silently.

Wrapper-specific behaviour lives in `lib/ingest/happ/` and plugs in through
the one `IngestRegistry` (`happ_module.dart`): a resolver for the Happ
launcher page and a fetch strategy that makes two requests in parallel, one
as itself and one as the Happ client, and keeps the body with more servers
(a tie keeps its own). Building the registry without it leaves every other
format working, with one plain request per fetch.
