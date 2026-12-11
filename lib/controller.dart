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
import 'package:flint/ingest/synthesize.dart';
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
import 'package:flint/providers/port_taken.dart';
import 'package:flint/ui/screens/home/profile_actions.dart';
import 'package:flint/providers/script_rollbacks.dart';
import 'package:flint/providers/network_rules_settings.dart';
import 'package:flint/profile_routing/override_targets.dart';
import 'package:flint/profile_routing/checked_write.dart';
import 'package:flint/profile_routing/override_order.dart';
import 'package:flint/profile_routing/profile_problem.dart';
import 'package:flint/profile_routing/provider_spec.dart';
import 'package:flint/profile_routing/reapply.dart';
import 'package:flint/profile_routing/rule_codec.dart';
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
import 'package:flint/services/routing_model.dart';
import 'package:flint/telemetry/consent.dart';
import 'package:flint/telemetry/telemetry.dart';
import 'package:flint/state.dart';
import 'package:flint/update/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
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
part 'controllers/routing_constructor_controller.dart';
part 'controllers/geo_controller.dart';

class AppController {
  late WidgetRef _ref;
  bool isAttach = false;

  // Opens when attach settles, pass or fail: until then attach owns connecting the core.
  final _startup = Gate();

  // The launch's own start or apply is still to come. A start asked for
  // before attach gets to it (the tile, Home's button) takes its place.
  bool _launchStatusPending = true;

  static AppController? _instance;

  AppController._internal();

  factory AppController() {
    _instance ??= AppController._internal();
    return _instance!;
  }

  Future<void> attach(WidgetRef ref) async {
    _ref = ref;
    try {
      await _init();
      isAttach = true;
    } finally {
      _startup.open();
    }
  }
}

final appController = AppController();
