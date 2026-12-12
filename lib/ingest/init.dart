import 'dart:convert';

import 'package:flint/common/request.dart';
import 'package:flint/ingest/happ/happ_module.dart';
import 'package:flint/ingest/registry.dart';

// The raw honest GET a fetch strategy builds on. Flattens dio's multi-value
// headers to lowercased single values for the pipeline's meta lookup, read
// as UTF-8 where they are (a plain `Profile-Title: Дом`).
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
    if (v.isNotEmpty) flat[k.toLowerCase()] = utf8HeaderValue(v.first);
  });
  return (body: resp.data ?? '', headers: flat);
}

// HTTP hands a header's bytes over one character each (Latin-1); the bytes of
// a value that are valid UTF-8 are read as UTF-8, any other value is left.
String utf8HeaderValue(String v) {
  if (v.codeUnits.every((c) => c < 0x80) || v.codeUnits.any((c) => c > 0xFF)) {
    return v;
  }
  try {
    return utf8.decode(latin1.encode(v));
  } on FormatException {
    return v;
  }
}

/// The registry the app ingests with. A top-level final rather than a
/// provider: [Profile.update] and the subscription materializer ingest
/// without a Ref. It is built from code and never changes, so there is no
/// state to reset. To turn the Happ module off, build it with no resolver
/// and a strategy that calls [requestRawFetch] once.
final IngestRegistry appIngestRegistry = happIngestRegistry(requestRawFetch);
