import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/manager/manager.dart';
import 'package:flint/plugins/app.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/providers/vpn_reestablish_signal.dart';
import 'package:flint/state.dart';
import 'package:flint/ui/iskra/gallery.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/shell/shell.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'controller.dart';

class Application extends ConsumerStatefulWidget {
  const Application({super.key});

  @override
  ConsumerState<Application> createState() => ApplicationState();
}

class ApplicationState extends ConsumerState<Application> {
  Timer? _autoUpdateProfilesTaskTimer;
  bool _preHasVpn = false;

  final _pageTransitionsTheme = const PageTransitionsTheme(
    builders: <TargetPlatform, PageTransitionsBuilder>{
      TargetPlatform.android: commonSharedXPageTransitions,
    },
  );

  // A picked accent is used as is; none means the wallpaper colour
  // (Material You), read through the scheme the app already derives from it.
  Color _accent(Brightness brightness, int? primaryColor) {
    if (primaryColor != null) return Color(primaryColor);
    return ref.read(genColorSchemeProvider(brightness)).primary;
  }

  ThemeData _theme(Brightness brightness, ThemeProps props) {
    return buildIskraTheme(
      brightness: brightness,
      accent: _accent(brightness, props.primaryColor),
      pureBlack: props.pureBlack,
    ).copyWith(pageTransitionsTheme: _pageTransitionsTheme);
  }

  @override
  void initState() {
    super.initState();
    // Another network under the VPN: a tunnel that passes nothing may be set
    // up again once more.
    // The VPN's list of kinds may stay the same: the check looks again too.
    app?.listenUnderlyingNetwork((id) {
      if (ref.read(tunnelRecreateProvider.notifier).underlying(id)) {
        appController.addCheckIp();
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      try {
        await appController.attach(ref);
      } catch (e, s) {
        commonPrint.log(
          'AppController.attach failed: ${errorText(e)}\n$s',
          logLevel: LogLevel.error,
        );
        return;
      }
      _autoUpdateProfilesTask();
      appController.initLink();
      unawaited(app?.initShortcuts());
    });
  }

  void _autoUpdateProfilesTask() {
    _autoUpdateProfilesTaskTimer = Timer(const Duration(minutes: 20), () async {
      await appController.autoUpdateProfiles();
      _autoUpdateProfilesTask();
    });
  }

  Widget _buildPlatformState({required Widget child}) {
    return AndroidManager(child: TileManager(child: child));
  }

  Widget _buildState({required Widget child}) {
    return GlobalProxyWatchdogManager(
      child: AppStateManager(
        child: CoreManager(
          child: NetworkRulesBridge(
            child: ConnectivityManager(
              onConnectivityChanged: (results) async {
                commonPrint.log('connectivityChanged ${results.toString()}');
                unawaited(appController.updateLocalIp());
                final hasVpn = results.contains(ConnectivityResult.vpn);
                if (_preHasVpn == hasVpn) {
                  appController.addCheckIp();
                }
                _preHasVpn = hasVpn;
              },
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlatformApp({required Widget child}) {
    return VpnManager(child: child);
  }

  Widget _buildApp({required Widget child}) {
    return ThemeManager(child: child);
  }

  @override
  Widget build(context) {
    return Consumer(
      builder: (_, ref, child) {
        final locale = ref.watch(
          appSettingProvider.select((state) => state.locale),
        );
        final themeProps = ref.watch(themeSettingProvider);
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          navigatorKey: globalState.navigatorKey,
          navigatorObservers: [toastCover],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          builder: (_, child) {
            return AppEnvManager(
              child: _buildApp(
                child: _buildPlatformState(
                  child: _buildState(child: _buildPlatformApp(child: child!)),
                ),
              ),
            );
          },
          scrollBehavior: BaseScrollBehavior(),
          title: appName,
          locale: utils.getLocaleForString(locale),
          supportedLocales: AppLocalizations.delegate.supportedLocales,
          themeMode: themeProps.themeMode,
          theme: _theme(Brightness.light, themeProps),
          darkTheme: _theme(Brightness.dark, themeProps),
          routes: kDebugMode
              ? {IskraGalleryPage.route: (_) => const IskraGalleryPage()}
              : const {},
          home: child!,
        );
      },
      child: const AppShell(),
    );
  }

  @override
  void dispose() {
    linkManager.destroy();
    _autoUpdateProfilesTaskTimer?.cancel();
    unawaited(appController.handleExit());
    super.dispose();
  }
}
