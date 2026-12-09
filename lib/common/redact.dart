final _link = RegExp(r'\b([A-Za-z][A-Za-z0-9+.-]*)://(\S*)');
final _authority = RegExp(
  r'^(?:[^/?#@]*@)?([A-Za-z0-9.-]+|\[[0-9A-Fa-f:.]+\])',
);

/// [text] with every link in it cut down to what may be logged: a site to its
/// host, as the rest of a subscription's address is as good as a password;
/// any other link (`vless://…`) to its scheme.
String redactLinks(String text) => text.replaceAllMapped(_link, (link) {
  final scheme = link[1]!;
  final site = const {'http', 'https'}.contains(scheme.toLowerCase());
  final host = site ? _authority.firstMatch(link[2]!)?.group(1) : null;
  return '$scheme://${host == null ? '' : '$host/'}…';
});
