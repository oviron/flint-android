/// The apps a whitelist lets into the tunnel: those of `tun.include-package`
/// ([include]) that `tun.exclude-package` ([exclude]) does not name. The
/// editor shows the profile so and the VPN runs it so. An empty result
/// means only Flint itself, which the VPN service always lets in; it never
/// falls back to the whole include list, which would tunnel apps the editor
/// shows as bypassed.
List<String> tunnelAcceptList(List<String> include, List<String> exclude) {
  final excluded = exclude.toSet();
  return List.unmodifiable(include.where((p) => !excluded.contains(p)));
}
