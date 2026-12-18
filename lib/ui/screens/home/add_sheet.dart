import 'dart:async';

import 'package:flint/controllers/profiles_controller.dart';
import 'package:flint/common/common.dart';
import 'package:flint/ui/ui_host.dart';
import 'package:flint/controller.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/ingest/normalize.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/ui/screens/scan/scan_screen.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:flint/ui/routes.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'onboarding_controller.dart';
import 'home_state.dart';

/// The add sheet: the clipboard first, then QR, file, link and an empty
/// profile.
Future<void> showAddProfileSheet(BuildContext context) {
  return showIskraSheet<void>(
    context: context,
    title: AppLocalizations.of(context).homeAddProfile,
    builder: (_) => const AddProfileSheetBody(),
  );
}

/// Reads the clipboard once, when the screen that offers it opens; null when
/// it holds nothing Flint can import.
Future<String?> readImportableClipboard() async {
  final data = await Clipboard.getData(Clipboard.kTextPlain);
  final text = data?.text?.trim();
  if (text == null || text.isEmpty || !isIngestable(text)) return null;
  return text;
}

/// What to show of importable clipboard [text]: a masked link, or a word
/// for a pasted profile.
String clipboardPreview(AppLocalizations l10n, String text) {
  final masked = maskLink(text);
  return masked.isEmpty ? l10n.homeClipboardText : masked;
}

/// Opens the camera and returns the text of a scanned code.
Future<String?> scanCode(BuildContext context) =>
    BaseNavigator.push<String>(context, const ScanScreen());

/// A pasted or scanned key goes through the same checked first connection
/// as onboarding; a subscription address is only added, as before.
void importText(WidgetRef ref, String text) {
  // The steps show on Home: close the sheets over it first.
  uiHost.navigatorKey.currentState?.popUntil((route) => route.isFirst);
  ref.read(appControllerProvider).toPage(PageLabel.dashboard);
  if (isSubscriptionUrl(text)) {
    unawaited(ref.read(profilesControllerProvider).addProfileFromText(text));
  } else {
    unawaited(ref.read(onboardingProvider.notifier).submit(text));
  }
}

class AddProfileSheetBody extends ConsumerStatefulWidget {
  const AddProfileSheetBody({super.key});

  @override
  ConsumerState<AddProfileSheetBody> createState() =>
      _AddProfileSheetBodyState();
}

class _AddProfileSheetBodyState extends ConsumerState<AddProfileSheetBody> {
  String? _clipboard;

  // Read again when the person comes back: a link copied in another app
  // meanwhile shows up.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _readClipboard);
    _readClipboard();
  }

  void _readClipboard() => unawaited(
    readImportableClipboard().then((text) {
      if (mounted) setState(() => _clipboard = text);
    }),
  );

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _import(String text) {
    Navigator.of(context).pop();
    importText(ref, text);
  }

  Future<void> _scan() async {
    final navigator = Navigator.of(context);
    final text = await scanCode(context);
    if (text == null) return;
    navigator.pop();
    importText(ref, text);
  }

  void _file() {
    Navigator.of(context).pop();
    unawaited(ref.read(profilesControllerProvider).addProfileFormFile());
  }

  Future<void> _empty(String label) async {
    Navigator.of(context).pop();
    final profile = await ref
        .read(profilesControllerProvider)
        .addEmptyProfile(label);
    final host = uiHost.navigatorKey.currentContext;
    if (profile == null || host == null || !host.mounted) return;
    await IskraRoutes.openProfileEditor(host, profile.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final t = context.iskra;
    final clipboard = _clipboard;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: IskraSpace.s3,
      children: [
        if (clipboard != null)
          IskraCard(
            style: IskraCardStyle.warm,
            padding: const EdgeInsets.all(IskraSpace.card),
            onTap: () => _import(clipboard),
            child: Row(
              spacing: IskraSpace.s3_5,
              children: [
                const IskraIconPlate(icon: IskraIcons.clipboard, accent: true),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.homePasteClipboard,
                        style: IskraType.bodyL
                            .weight(FontWeight.w500)
                            .copyWith(color: t.text),
                      ),
                      Text(
                        clipboardPreview(l10n, clipboard),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: IskraType.monoS.copyWith(color: t.text2),
                      ),
                    ],
                  ),
                ),
                IskraIcon(IskraIcons.chevronRight, size: 20, color: t.text3),
              ],
            ),
          ),
        IskraCardList(
          children: [
            IskraRow(
              icon: IskraIcons.qr,
              title: l10n.homeQr,
              subtitle: l10n.homeQrHint,
              trailing: const IskraTrailing.chevron(),
              onTap: () => unawaited(_scan()),
            ),
            IskraRow(
              icon: IskraIcons.file,
              title: l10n.homeFile,
              subtitle: l10n.homeFileHint,
              trailing: const IskraTrailing.chevron(),
              onTap: _file,
            ),
            IskraRow(
              icon: IskraIcons.link,
              title: l10n.homeLink,
              subtitle: l10n.homeLinkHint,
              trailing: const IskraTrailing.chevron(),
              onTap: () => IskraSheet.of(context).push(
                IskraSheetPage(
                  title: l10n.homeLink,
                  crumb: l10n.homeAddProfile,
                  builder: (_) => const AddLinkPage(),
                ),
              ),
            ),
            IskraRow(
              icon: IskraIcons.plus,
              title: l10n.homeEmptyProfile,
              subtitle: l10n.homeEmptyProfileHint,
              trailing: const IskraTrailing.chevron(),
              onTap: () => unawaited(_empty(l10n.homeEmptyProfileName)),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: IskraSpace.s1),
          child: Text(
            l10n.homeClipboardNote,
            style: IskraType.caption.copyWith(color: t.text2),
          ),
        ),
      ],
    );
  }
}

/// The "Link" page of the add sheet: an address typed by hand.
class AddLinkPage extends ConsumerStatefulWidget {
  const AddLinkPage({super.key});

  @override
  ConsumerState<AddLinkPage> createState() => _AddLinkPageState();
}

class _AddLinkPageState extends ConsumerState<AddLinkPage> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (!isIngestable(text)) {
      final l10n = AppLocalizations.of(context);
      if (isEmptyProxiesClashYaml(text)) {
        setState(() => _error = l10n.quickStartNoServers);
        return;
      }
      // A refused link says why, not only that it does not read.
      final refused = refusalMessage(
        normalize(text).refused,
        l10n,
        nothingImported: true,
      );
      setState(() => _error = refused ?? l10n.homeLinkInvalid);
      return;
    }
    Navigator.of(context).pop();
    importText(ref, text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: IskraSpace.s4,
      children: [
        IskraTextField(
          label: l10n.homeLinkField,
          hint: l10n.homeLinkFieldHint,
          controller: _controller,
          error: _error,
          mono: true,
          autofocus: true,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.done,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          onSubmitted: (_) => _submit(),
        ),
        IskraButton.primary(
          label: l10n.homeAdd,
          expand: true,
          onPressed: _submit,
        ),
      ],
    );
  }
}
