import 'package:flint/common/print.dart';
import 'package:flint/ingest/happ/happ_identity.dart';
import 'package:flint/ingest/normalize.dart';
import 'package:flint/ingest/registry.dart';
import 'package:yaml/yaml.dart';

typedef HeaderDecorator =
    Future<Map<String, String>> Function({Map<String, String>? base});

// Fetches honestly and as the Happ client and keeps the body with more proxies (some
// panels gate nodes behind the Happ identity); a tie keeps the honest one, so the device
// id is not leaked for nothing. If both fail, the honest error (HTTP status, body) surfaces.
class HappFetchStrategy implements FetchStrategy {
  HappFetchStrategy({required RawFetch rawFetch, HeaderDecorator? happIdentity})
    : _rawFetch = rawFetch,
      _happIdentity = happIdentity ?? happHeaders;

  final RawFetch _rawFetch;
  final HeaderDecorator _happIdentity;

  @override
  Future<FetchResult> fetch(String url, {Map<String, String>? headers}) async {
    Object? honestError;
    final honestFuture = Future.sync(() => _rawFetch(url, headers: headers))
        .then<FetchResult?>(
          (r) => r,
          onError: (Object e) {
            honestError = e;
            return null;
          },
        );
    // The Happ try is a second chance: its failure is no news, the honest
    // fetch's result or error is what is told.
    final happFuture = _happIdentity(
      base: headers,
    ).then((h) => _tryFetch(url, h)).catchError(_secondChanceLost);
    final [honest, happ] = await Future.wait([honestFuture, happFuture]);

    if (happ != null &&
        (honest == null || _count(happ.body) > _count(honest.body))) {
      return happ;
    }
    if (honest != null) return honest;
    if (happ != null) return happ;
    throw honestError!;
  }

  Future<FetchResult?> _tryFetch(
    String url,
    Map<String, String>? headers,
  ) async {
    try {
      return await _rawFetch(url, headers: headers);
    } catch (e) {
      // Whatever the panel or the network threw: the honest fetch speaks.
      return _secondChanceLost(e);
    }
  }

  // The Happ try failed. Said in the log only, since the honest fetch's
  // result or error is what the person is told; only the kind of error,
  // since what a panel answers may carry the subscription's token.
  static FetchResult? _secondChanceLost(Object e) {
    commonPrint.log('happ fetch failed: ${e.runtimeType}');
    return null;
  }

  // Compare bodies by node count across formats. A clash document normalizes to
  // zero (it is a passthrough, not a proxy list), so count its `proxies:` block
  // directly, otherwise a thin xray body would always beat a full clash config.
  int _count(String body) {
    if (isClashDocument(body)) return _clashProxyCount(body);
    return normalize(body).proxies.length;
  }

  // A body that does not parse as YAML has no proxies to count.
  int _clashProxyCount(String body) {
    try {
      final doc = loadYaml(body);
      final proxies = doc is Map ? doc['proxies'] : null;
      return proxies is List ? proxies.length : 0;
    } on YamlException {
      return 0;
    }
  }
}
