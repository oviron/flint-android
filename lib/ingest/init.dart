import 'package:flint/common/request.dart';
import 'package:flint/ingest/happ/happ_module.dart';
import 'package:flint/ingest/registry.dart';

// The raw honest GET a fetch strategy builds on. Flattens dio's multi-value
// headers to lowercased single values for the pipeline's meta lookup.
Future<FetchResult> requestRawFetch(
  String url, {
  Map<String, String>? headers,
}) async {
  final resp = await request.getTextResponseForUrl(
    url,
    headers: headers,
    subscription: true,
  );
  final flat = <String, String>{};
  resp.headers.forEach((k, v) {
    if (v.isNotEmpty) flat[k.toLowerCase()] = v.first;
  });
  return (body: resp.data ?? '', headers: flat);
}

/// The registry the app ingests with. A top-level final rather than a
/// provider: [Profile.update] and the subscription materializer ingest
/// without a Ref. It is built from code and never changes, so there is no
/// state to reset. To turn the Happ module off, build it with no resolver
/// and a strategy that calls [requestRawFetch] once.
final IngestRegistry appIngestRegistry = happIngestRegistry(requestRawFetch);
