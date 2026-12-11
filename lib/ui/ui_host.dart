import 'dart:async';

import 'package:animations/animations.dart';
import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/app.dart' show Loading;
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Dialogs and notices for code with no context of its own (the
/// controllers, the managers, model code), over whatever page the root
/// navigator ([navigatorKey]) shows.
class UiHost {
  final navigatorKey = GlobalKey<NavigatorState>();

  Future<bool?> showMessage({
    required InlineSpan message,
    BuildContext? context,
    String? title,
    String? confirmText,
    String? cancelText,
    bool cancelable = true,
    bool? dismissible,
  }) async {
    return await showCommonDialog<bool>(
      context: context,
      dismissible: dismissible,
      child: Builder(
        builder: (context) => IskraDialog(
          title: title ?? appLocalizations.tip,
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 200),
            child: SingleChildScrollView(
              child: SelectableText.rich(
                TextSpan(
                  style: IskraType.bodyS.copyWith(color: context.iskra.text2),
                  children: [message],
                ),
              ),
            ),
          ),
          actions: [
            if (cancelable)
              IskraButton.text(
                label: cancelText ?? appLocalizations.cancel,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            IskraButton.primary(
              label: confirmText ?? appLocalizations.confirm,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
  }

  Future<T?> showCommonDialog<T>({
    required Widget child,
    BuildContext? context,
    bool? dismissible,
    bool filter = true,
  }) async {
    return await showModal<T>(
      useRootNavigator: false,
      context: context ?? navigatorKey.currentContext!,
      configuration: FadeScaleTransitionConfiguration(
        barrierColor: Colors.black38,
        barrierDismissible: dismissible ?? true,
      ),
      builder: (_) => child,
      filter: filter ? commonFilter : null,
    );
  }

  void showNotifier(String text, {MessageActionState? actionState}) {
    if (text.isEmpty) {
      return;
    }
    navigatorKey.currentContext?.showNotifier(text, actionState: actionState);
  }

  /// Runs [futureFunction] and tells what went wrong instead of throwing:
  /// a notice, or with [silence] off a dialog titled [title]. Null on a
  /// failure, unless [rethrowOnError].
  Future<T?> safeRun<T>(
    FutureOr<T> Function() futureFunction, {
    String? title,
    VoidCallback? onStart,
    VoidCallback? onEnd,
    bool silence = true,
    bool rethrowOnError = false,
  }) async {
    try {
      if (onStart != null) {
        onStart();
      }
      final res = await futureFunction();
      return res;
    } catch (e, s) {
      commonPrint.log(
        '$title ===> ${errorText(e)}, $s',
        logLevel: rethrowOnError ? LogLevel.error : LogLevel.warning,
      );
      if (silence) {
        showNotifier(errorText(e));
      } else {
        unawaited(
          showMessage(
            title: title ?? appLocalizations.tip,
            message: TextSpan(text: errorText(e)),
            // A report, not a question: one button to close it.
            confirmText: appLocalizations.actionClose,
            cancelable: false,
          ),
        );
      }
      if (rethrowOnError) rethrow;
      return null;
    } finally {
      if (onEnd != null) {
        onEnd();
      }
    }
  }

  /// [task] with [loading] on while it runs; what it throws is told as
  /// [safeRun] tells it.
  Future<T?> loadingRun<T>(
    FutureOr<T> Function() task, {
    Loading? loading,
    String? title,
    bool silence = false,
  }) => safeRun(
    task,
    silence: silence,
    title: title,
    onStart: loading?.start,
    onEnd: loading == null ? null : () => unawaited(loading.stop()),
  );

  /// The disclaimer a first start asks to agree to; false for «Exit».
  Future<bool> showDisclaimer() async {
    return await showCommonDialog<bool>(
          dismissible: false,
          child: Builder(
            builder: (context) => IskraDialog(
              title: appLocalizations.disclaimer,
              text: appLocalizations.disclaimerDesc,
              actions: [
                IskraButton.text(
                  label: appLocalizations.exit,
                  onPressed: () => Navigator.of(context).pop<bool>(false),
                ),
                IskraButton.primary(
                  label: appLocalizations.agree,
                  onPressed: () => Navigator.of(context).pop<bool>(true),
                ),
              ],
            ),
          ),
        ) ??
        false;
  }

  Future<void> openUrl(String url) async {
    final res = await showMessage(
      message: TextSpan(text: url),
      title: appLocalizations.externalLink,
      confirmText: appLocalizations.go,
    );
    if (res != true) {
      return;
    }
    unawaited(overFlint(() => launchUrl(Uri.parse(url))));
  }
}

/// The app's one root navigator. The controllers take it through
/// [uiHostProvider]; the app's [MaterialApp] and model code with no provider
/// graph (a profile's update) reach it here.
final uiHost = UiHost();

final uiHostProvider = Provider<UiHost>((_) => uiHost);
