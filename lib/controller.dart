import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' show max;
import 'dart:ui' show PlatformDispatcher;
import 'dart:typed_data';

import 'package:flint/common/read_epoch.dart';
import 'package:flint/common/restore_transaction.dart';
import 'package:flint/common/start_config.dart';
import 'package:flint/core/core.dart';
import 'package:flint/core/interface.dart' show CoreNoAnswer, coreNoReply;
import 'package:flint/enum/enum.dart';
import 'package:flint/ingest/normalize.dart';
import 'package:flint/ingest/pipeline.dart';
import 'package:flint/library/swap.dart';
import 'package:flint/network_rules/mirror.dart';
import 'package:flint/network_rules/model.dart' show NetworkRule;
import 'package:flint/providers/network_rules.dart' show bakeInTurn;
import 'package:flint/plugins/app.dart';
import 'package:flint/plugins/config_transactions.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/plugins/transfer.dart';
import 'package:flint/providers/applied_port_auth.dart';
import 'package:flint/providers/cold_config.dart' show ApplyVerdict;
import 'package:flint/providers/plugins.dart';
import 'package:flint/providers/port_taken.dart';
import 'package:flint/ui/screens/home/profile_actions.dart';
import 'package:flint/providers/script_rollbacks.dart';
import 'package:flint/providers/network_rules_settings.dart';
import 'package:flint/profile_routing/checked_write.dart';
import 'package:flint/profile_routing/profile_problem.dart';
import 'package:flint/profile_routing/provider_spec.dart';
import 'package:flint/profile_routing/yaml_rules_io.dart';
import 'package:flint/providers/core_failure.dart';
import 'package:flint/providers/profile_refusal.dart';
import 'package:flint/providers/provider_quota.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/vpn_reestablish_signal.dart';
import 'package:flint/services/profile_queue.dart';
import 'package:flint/services/profile_setup_service.dart';
import 'package:flint/services/profile_write.dart';
import 'package:flint/services/quickstart_config_service.dart';
import 'package:flint/telemetry/consent.dart';
import 'package:flint/telemetry/telemetry.dart';
import 'package:flint/state.dart';
import 'package:flint/update/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flint/services/script_evaluator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart' show compute;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' show join;

import 'common/common.dart';
import 'database/database.dart';
import 'models/models.dart';
import 'providers/database.dart';

part 'controllers/init_controller.dart';
part 'controllers/state_controller.dart';
part 'controllers/profiles_controller.dart';
part 'controllers/logs_controller.dart';
part 'controllers/proxies_controller.dart';
part 'controllers/setup_controller.dart';
part 'controllers/network_rules_cache_controller.dart';
part 'controllers/core_controller.dart';
part 'controllers/system_controller.dart';
part 'controllers/backup_controller.dart';
part 'controllers/store_controller.dart';
part 'controllers/common_controller.dart';
part 'controllers/app_routing_controller.dart';
part 'controllers/profile_write_controller.dart';
part 'controllers/geo_controller.dart';

/// The app's controller: what the screens, the managers and the service's
/// callbacks ask the app to do. Built from the provider graph, so it never
/// exists without one.
final appControllerProvider = Provider<AppController>(AppController.new);

class AppController {
  final Ref _ref;

  AppController(this._ref);

  CoreController get _core => _ref.read(coreControllerProvider);

  Service? get _service => _ref.read(servicePluginProvider);

  SerialQueue get _profileQueue => _ref.read(profileQueueProvider);

  UiHost get _ui => _ref.read(uiHostProvider);

  ConfigTransactions? get _transactions =>
      _ref.read(configTransactionsProvider);

  // Opens when the launch settles, pass or fail: until then the launch owns
  // connecting the core. A launch that exits leaves it shut, so nothing
  // asked for meanwhile runs.
  final _startup = Gate();

  // The launch's own start or apply is still to come. A start asked for
  // before the launch gets to it (the tile, Home's button) takes its place.
  bool _launchStatusPending = true;

  /// Runs the launch: the dialogs a first start asks, the core, and the
  /// tunnel as the settings say.
  Future<void> launch() async {
    commonPrint.attach(_sinkLog);
    request.attach(_RunOf(_ref));
    _ref.onDispose(() {
      commonPrint.attach(null);
      request.attach(null);
    });
    var exited = false;
    try {
      exited = !await _init();
    } finally {
      if (!exited) _startup.open();
    }
  }
}

// The run as the app's own requests read it.
class _RunOf implements RunView {
  final Ref _ref;

  const _RunOf(this._ref);

  @override
  String get userAgent => _ref
      .read(appSettingProvider)
      .userAgent
      .takeFirstValid([globalState.packageInfo.ua]);

  @override
  bool get isStart => _ref.read(isStartProvider);

  @override
  Mode get mode => _ref.read(patchClashConfigProvider).mode;

  @override
  bool get applyingConfig => _ref.read(appliedCoreProvider).applying;
}
