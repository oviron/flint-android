import 'package:flint/core/controller.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/plugins/config_transactions.dart';
import 'package:flint/plugins/service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// The platform as the controllers reach it: the core behind the service, the
// service that runs the tunnel and the coordinator of accepted configs. One
// instance each in the app; tests hand fakes.

final coreControllerProvider = Provider<CoreController>((_) => coreController);

/// None off Android.
final servicePluginProvider = Provider<Service?>((_) => service);

/// None off Android.
final configTransactionsProvider = Provider<ConfigTransactions?>((_) => app);
