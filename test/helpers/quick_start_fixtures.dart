import 'package:flint/common/constant.dart';
import 'package:flint/common/yaml.dart';
import 'package:flint/ingest/synthesize.dart';
import 'package:flint/profile_routing/routing_model.dart';

/// The config quick start makes of one made-up link, before its routing.
String quickStartEnvelope() => yaml.encode(
  synthesize((
    proxies: [
      {'name': 'n1', 'type': 'vless', 'server': '192.0.2.1', 'port': 443},
    ],
    groups: null,
    skipped: 0,
    refused: const [],
  )),
);

/// What quick start wrote of [envelope] before the fix: the model's default
/// mode, whitelist, keeps Flint alone in the tunnel. [sentinel] stands for
/// Flint's package, to tell it from the running one.
String flintAloneFile(String envelope, {String? sentinel}) {
  final text = const RoutingModel(
    exitGroup: quickStartExitGroup,
    lists: [],
    scenarios: [],
    apps: [],
    defaultRoute: toVpn,
  ).patchOnto(envelope);
  return sentinel == null
      ? text
      : text.replaceAll(runningPackageName, sentinel);
}
