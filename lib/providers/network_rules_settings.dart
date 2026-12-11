import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'generated/network_rules_settings.g.dart';

@Riverpod(keepAlive: true)
class NetworkRulesSettings extends _$NetworkRulesSettings
    with AutoDisposeNotifierMixin {
  @override
  NetworkRulesProps build() {
    return const NetworkRulesProps();
  }

  void setEnabled(bool value) {
    update((s) => s.copyWith(enabled: value));
  }

  void setDefaultAction(DefaultNetworkAction value) {
    update((s) => s.copyWith(defaultAction: value));
  }
}
