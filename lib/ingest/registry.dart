// The two extension points the Happ module (or any future wrapper module) plugs
// into. With no resolver and a fetch that is one plain GET, every
// non-wrapper input still ingests.

typedef FetchResult = ({String body, Map<String, String> headers});

// Stage 0: rewrite a launcher/wrapper input to a concrete subscription URL or
// inline body. Return null to pass the input through untouched.
abstract class Resolver {
  String? resolve(String input);
}

// Stage 1: fetch a subscription URL to its body + response headers: one
// honest GET, or a module's richer strategy.
abstract class FetchStrategy {
  Future<FetchResult> fetch(String url, {Map<String, String>? headers});
}

// The one raw network call a strategy builds on, injected so it stays
// unit-testable without a real request client.
typedef RawFetch =
    Future<FetchResult> Function(String url, {Map<String, String>? headers});

/// The extension points one ingestion runs with: resolvers in order, and
/// the fetch. Built once from code and never changed, so a test makes its
/// own instead of resetting a shared one.
class IngestRegistry {
  const IngestRegistry({
    this.resolvers = const [],
    required this.fetchStrategy,
  });

  final List<Resolver> resolvers;
  final FetchStrategy fetchStrategy;

  /// Applies [resolvers] in order; the first rewrite wins.
  String resolve(String input) {
    for (final resolver in resolvers) {
      final out = resolver.resolve(input);
      if (out != null) return out;
    }
    return input;
  }

  Future<FetchResult> fetch(String url, {Map<String, String>? headers}) =>
      fetchStrategy.fetch(url, headers: headers);
}
