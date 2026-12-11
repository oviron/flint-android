import 'package:flint/ingest/happ/happ_fetch.dart';
import 'package:flint/ingest/happ/happ_resolver.dart';
import 'package:flint/ingest/registry.dart';

// The entire Happ integration: one resolver (stage 0) plus one fetch strategy
// (stage 1). Build the app's registry without it to disable Happ; the core
// then ingests every non-Happ format with a single honest fetch and no
// rewrite.
IngestRegistry happIngestRegistry(RawFetch rawFetch) => IngestRegistry(
  resolvers: [HappResolver()],
  fetchStrategy: HappFetchStrategy(rawFetch: rawFetch),
);
