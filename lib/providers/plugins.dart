import 'package:flint/common/country_code_cache.dart';
import 'package:flint/core/controller.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/plugins/config_transactions.dart';
import 'package:flint/plugins/service.dart';
import 'package:flint/providers/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// The platform as the controllers reach it: the core behind the service, the
// service that runs the tunnel and the coordinator of accepted configs. One
// instance each in the app; tests hand fakes.
//
// What stays a top-level object, and why. Code in the provider graph reaches
// each through its provider where it has one, so a test can replace it.
// - coreController, coreEventManager (coreControllerProvider), and the
//   platform channels service and app (servicePluginProvider,
//   configTransactionsProvider): one core and one service per process,
//   also used by code outside the graph (the core's own helpers, the
//   managers' log levels).
// - database (databaseProvider), preferences, appPath: opened and read
//   before the graph exists, to build its first state (globalState's
//   startup, migrations, restoring a backup).
// - commonPrint and request: the logger and the HTTP client, used by plain
//   functions in every layer; the graph attaches what they report to
//   (CommonPrint.attach, Request.attach).
// - uiHost (uiHostProvider): the navigator key the MaterialApp is built
//   with before any provider.
// - linkManager: one listener on the platform's app-link stream.
// - runningPackageName: set once at startup (initRunningPackageName).
// - corePort: the claim on the core's port, kept on the Android side; a
//   test hands its own store.
// - provider_cache.dart's lock and holds: they guard files on disk every
//   caller in the process shares, so one per provider container would let
//   two sweeps run at once.
// - utils, yaml, system, picker, snowflake, indexing: helpers with no state
//   a test would need to replace.

final coreControllerProvider = Provider<CoreController>((_) => coreController);

/// None off Android.
final servicePluginProvider = Provider<Service?>((_) => service);

/// None off Android.
final configTransactionsProvider = Provider<ConfigTransactions?>((_) => app);

/// The countries of connection addresses, one cache per run of the core:
/// a change of its state starts a fresh one, as a restarted core may read
/// another database.
final countryCodeCacheProvider = Provider<CountryCodeCache>((ref) {
  ref.watch(coreStatusProvider);
  return CountryCodeCache(
    fetch: ref.watch(coreControllerProvider).getCountryCode,
  );
});
