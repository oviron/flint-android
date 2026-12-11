import 'dart:async';
import 'dart:io';

import 'package:flint/common/common.dart';
import 'package:flint/controllers/subscription_materializer.dart';
import 'package:flint/core/core.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/profile_routing/provider_spec.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/providers/database.dart';
import 'package:flint/providers/plugins.dart';
import 'package:flint/providers/provider_quota.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/read_settled.dart';
import 'package:flint/services/profile_setup_service.dart';
import 'package:flint/services/script_evaluator.dart';
import 'package:flint/state.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final configBuilderProvider = Provider<ConfigBuilder>(ConfigBuilder.new);

/// Builds the config the core runs for a profile: its file through the
/// core's parse, the override or script, the app's settings, the port's
/// login and the subscriptions the core cannot fetch itself.
class ConfigBuilder {
  final Ref _ref;

  ConfigBuilder(this._ref);

  CoreController get _core => _ref.read(coreControllerProvider);

  UiHost get _ui => _ref.read(uiHostProvider);

  SubscriptionMaterializer get _materializer => SubscriptionMaterializer(
    onQuota: (profileId, key, info) =>
        _ref.read(providerQuotaProvider.notifier).set(profileId, key, info),
    notify: _ui.showNotifier,
  );

  /// The config the core runs for a profile; with [rawYaml], for that text
  /// in place of the saved file. [scriptContents] stands in for the saved
  /// content of the scripts it names, by script ID.
  /// The subscriptions of [config] the core cannot fetch itself, as
  /// provider files; with [preview], read from the cache only and told to
  /// no one.
  Future<void> materializeSubscriptions(
    Map<String, dynamic> config,
    Profile? profile, {
    bool preview = false,
  }) => _materializer.materialize(config, profile, preview: preview);

  Future<Map<String, dynamic>> getProfile({
    required SetupState setupState,
    required ClashConfig patchConfig,
    String? rawYaml,
    Map<int, String> scriptContents = const {},
  }) async {
    if (setupState.profileId == null) {
      return {};
    }
    final networkVM2 = _ref.read(
      networkSettingProvider.select(
        (state) => VM2(state.appendSystemDns, state.routeMode),
      ),
    );
    final overrideDns = _ref.read(overrideDnsProvider);
    final appendSystemDns = networkVM2.a;
    final routeMode = networkVM2.b;
    final service = ProfileSetupService(
      // One read of the profile for the core's parse and for what it sets
      // itself, so a save meanwhile cannot mix two versions.
      loadRawProfile: (id) async {
        final yaml =
            rawYaml ??
            await File(await appPath.getProfilePath('$id')).readAsString();
        return dropCoreDefaults(await _core.getConfigWithData(yaml), yaml);
      },
      evaluateScript: _ref.read(scriptEvaluatorProvider).evaluate,
      loadScriptContent: (script) async =>
          scriptContents[script.id] ?? await script.content,
    );
    return service.buildConfig(
      ProfileSetupRequest(
        setupState: setupState,
        patchConfig: patchConfig,
        routeMode: routeMode,
        overrideDns: overrideDns,
        appendSystemDns: appendSystemDns,
        profilesPath: await appPath.profilesPath,
        defaultUserAgent: _ref.read(userAgentProvider),
        geoUpdateInterval: _ref.read(
          appSettingProvider.select((state) => state.geoUpdateInterval),
        ),
      ),
    );
  }

  Future<Map<String, dynamic>> getProfileWithId(
    int profileId, {
    Map<int, String> scriptContents = const {},
  }) async {
    var res = <String, dynamic>{};
    try {
      final setupState = await _ref.readSettled(
        setupStateProvider(profileId).future,
      );
      final patchClashConfig = _ref.read(patchClashConfigProvider);
      res = await getProfile(
        setupState: setupState,
        patchConfig: patchClashConfig,
        scriptContents: scriptContents,
      );
    } catch (e) {
      _ui.showNotifier(errorText(e));
    }
    return res;
  }

  Future<void Function()> reserveProviderFiles(
    int profileId,
    Map<String, dynamic> config,
  ) async {
    try {
      return await reserveProviderCache(
        await appPath.getProvidersRootPath(),
        profileId,
        config,
      );
    } catch (e) {
      commonPrint.log('reserveProviderCache: ${errorText(e)}');
      return () {};
    }
  }

  Future<void> claimProviderFiles(
    int profileId,
    Map<String, dynamic> config,
  ) async {
    try {
      await claimProviderCache(
        await appPath.getProvidersRootPath(),
        profileId,
        config,
        _ref.read(profilesProvider).map((profile) => profile.id),
      );
    } catch (e) {
      commonPrint.log('claimProviderCache: ${errorText(e)}');
    }
  }

  /// The last steps of a built [config], once its provider files are
  /// reserved: the port's login and the subscriptions the core cannot fetch
  /// itself, turned into provider files with their remark groups. The live
  /// apply and the network rules' bake both end here, so a start without the
  /// app runs the config the app would. With [cached], as for the bake, a
  /// subscription is read from the copy the last apply fetched, not the net.
  Future<void> finishConfig(
    Map<String, dynamic> config,
    Profile? profile, {
    bool cached = false,
  }) async {
    await ensureInboundAuth(
      config,
      systemProxy: _ref.read(vpnSettingProvider).systemProxy,
    );
    await _materializer.materialize(config, profile, preview: cached);
  }

  Future<Iterable<ProviderSpec>> proxyProviders(int id) async {
    try {
      final raw = await File(
        await appPath.getProfilePath(id.toString()),
      ).readAsString();
      return ProfileRulesDocument(raw).proxyProviders.values;
    } catch (e) {
      // Read as none: the xray providers of a file profile are not
      // fetched again, which the log says.
      commonPrint.log(
        'profile $id providers unreadable, no xray re-apply: ${errorText(e)}',
        logLevel: LogLevel.warning,
      );
      return const [];
    }
  }
}

/// The User-Agent of the app's subscription requests: the one set in the
/// settings, else the app's own.
final userAgentProvider = Provider<String>(
  (ref) => ref
      .watch(appSettingProvider.select((state) => state.userAgent))
      .takeFirstValid([globalState.packageInfo.ua]),
);
