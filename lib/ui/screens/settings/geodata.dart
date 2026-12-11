import 'dart:async';
import 'dart:io';

import 'package:flint/controllers/geo_controller.dart';
import 'package:flint/common/common.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
import 'package:flint/providers/profile_editor.dart';
import 'package:flint/providers/providers.dart';
import 'package:flint/ui/iskra/iskra.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'logic.dart';
import 'providers.dart';
import 'widgets.dart';

/// Back to the default geo database addresses and update interval.
void resetGeodata(WidgetRef ref) {
  ref
      .read(patchClashConfigProvider.notifier)
      .update((s) => s.copyWith(geoXUrl: defaultGeoXUrl));
  ref
      .read(appSettingProvider.notifier)
      .update((s) => s.copyWith(geoUpdateInterval: GeoUpdateInterval.weekly));
}

String geoItemDescription(AppLocalizations l, GeoItem item) =>
    switch (item.key) {
      'geoip' => l.setGeoipDesc,
      'geosite' => l.setGeositeDesc,
      'mmdb' => l.setMmdbDesc,
      'asn' => l.setAsnDesc,
      _ => item.label,
    };

/// The geo databases rules read: when they update, each one, and where
/// they come from.
class GeodataView extends ConsumerStatefulWidget {
  const GeodataView({super.key});

  @override
  ConsumerState<GeodataView> createState() => _GeodataViewState();
}

/// The busy mark of a geo update, which outlives the page.
const geoUpdatingKey = 'geodata';

/// Runs [update], the core's update of the databases in use ('' when done,
/// else why not), and returns its answer; null when one is running already.
/// Works on [container], not on a widget, so leaving the page mid-download
/// loses nothing.
Future<String?> runGeoUpdate(
  ProviderContainer container, {
  required Future<String> Function() update,
}) async {
  final key = isUpdatingProvider(geoUpdatingKey);
  if (container.read(key)) return null;
  // Held until the download ends, so the busy mark outlives the page and a
  // second tap after coming back does not start it again.
  final hold = container.listen(key, (_, _) {});
  container.read(key.notifier).value = true;
  try {
    return await update();
  } catch (e) {
    return errorText(e);
  } finally {
    container.read(key.notifier).value = false;
    hold.close();
    for (final item in geoItems) {
      container.invalidate(geoFileInfoProvider(item));
    }
    container.invalidate(geoCategoriesProvider);
  }
}

class _GeodataViewState extends ConsumerState<GeodataView> {
  Future<void> _update() async {
    final l = AppLocalizations.of(context);
    final error = await runGeoUpdate(
      ProviderScope.containerOf(context, listen: false),
      update: ref.read(geoControllerProvider).updateGeoDatabases,
    );
    if (!mounted || error == null) return;
    if (error.isEmpty) {
      showIskraToast(context, l.setGeoUpdated);
    } else {
      showIskraToast(
        context,
        error,
        icon: IskraIcons.error,
        tone: IskraTone.danger,
      );
    }
  }

  // The offline way to a database a profile needs: a file the person has.
  Future<void> _import(GeoItem item) async {
    final l = AppLocalizations.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    // Streamed to a local copy: a database is too large to read whole.
    final path = await appPath.tempFilePath;
    if (!await picker.pickFileTo(path)) return;
    try {
      await ref.read(geoControllerProvider).importGeoDatabase(item, path);
      container
        ..invalidate(geoFileInfoProvider(item))
        ..invalidate(geoCategoriesProvider);
      if (mounted) showIskraToast(context, l.setGeoImported(item.label));
    } catch (e) {
      if (!mounted) return;
      showIskraToast(
        context,
        errorText(e),
        icon: IskraIcons.error,
        tone: IskraTone.danger,
      );
    } finally {
      await File(path).safeDelete();
    }
  }

  Future<void> _editUrl(GeoItem item, String url) async {
    final l = AppLocalizations.of(context);
    final value = await showSetInputDialog(
      context,
      title: item.label,
      field: SetField(
        label: l.setGeoUrl,
        initial: url,
        mono: true,
        keyboardType: TextInputType.url,
        validator: (v) => v.isUrl ? null : l.setErrorUrl,
      ),
      resetTo: defaultGeoXUrl.toJson()[item.key] as String?,
    );
    if (value == null || value == url) return;
    ref.read(patchClashConfigProvider.notifier).update((s) {
      final map = s.geoXUrl.toJson();
      map[item.key] = value;
      return s.copyWith(geoXUrl: GeoXUrl.fromJson(map));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final interval = ref.watch(
      appSettingProvider.select((s) => s.geoUpdateInterval),
    );
    final urls = ref.watch(
      patchClashConfigProvider.select((s) => s.geoXUrl.toJson()),
    );
    final busy = ref.watch(isUpdatingProvider(geoUpdatingKey));
    final source = geoSourceOf([
      for (final item in geoItems) '${urls[item.key] ?? ''}',
    ]);
    return SettingsPage(
      title: l.setGeodata,
      onReset: () => resetGeodata(ref),
      resetText: l.setGeodataResetText,
      bottom: IskraDock(
        children: [
          IskraButton.primary(
            label: l.setGeoUpdateAll,
            icon: IskraIcons.refresh,
            large: true,
            busy: busy,
            onPressed: _update,
          ),
        ],
      ),
      children: [
        SetHint(
          l.setGeodataHint,
          padding: const EdgeInsets.fromLTRB(
            IskraSpace.s1,
            0,
            IskraSpace.s1,
            IskraSpace.s1,
          ),
        ),
        SectionHeader(l.setSectionGeoAuto),
        IskraSegmented<GeoUpdateInterval>(
          segments: [
            IskraSegment(value: GeoUpdateInterval.off, label: l.setOff),
            IskraSegment(value: GeoUpdateInterval.daily, label: l.setGeoDaily),
            IskraSegment(
              value: GeoUpdateInterval.every3Days,
              label: l.setGeoEvery3Days,
            ),
            IskraSegment(
              value: GeoUpdateInterval.weekly,
              label: l.setGeoWeekly,
            ),
          ],
          value: interval,
          onChanged: (v) => ref
              .read(appSettingProvider.notifier)
              .update((s) => s.copyWith(geoUpdateInterval: v)),
        ),
        SectionHeader(l.setSectionGeoBases),
        IskraCardList(
          children: [
            for (final item in geoItems)
              _GeoRow(
                item: item,
                onTap: () => _editUrl(item, '${urls[item.key] ?? ''}'),
                onImport: () => _import(item),
              ),
          ],
        ),
        SetHint(
          source == null ? l.setGeoSourceMixed : l.setGeoSource(source),
          padding: const EdgeInsets.fromLTRB(
            IskraSpace.s1,
            IskraSpace.s3,
            IskraSpace.s1,
            0,
          ),
        ),
      ],
    );
  }
}

class _GeoRow extends ConsumerWidget {
  final GeoItem item;
  final VoidCallback onTap;
  final VoidCallback onImport;

  const _GeoRow({
    required this.item,
    required this.onTap,
    required this.onImport,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final info = ref.watch(geoFileInfoProvider(item)).value;
    final detail = info == null
        ? l.setGeoMissing
        : '${info.size.traffic.show} · ${info.lastModified.lastUpdateTimeDesc}';
    return IskraRow(
      icon: IskraIcons.database,
      title: item.label,
      subtitle: '${geoItemDescription(l, item)}\n$detail',
      onTap: onTap,
      trailing: IskraTrailing.widget(
        IskraIconButton(
          icon: IskraIcons.upload,
          tooltip: l.setGeoImport(item.label),
          variant: IskraIconButtonVariant.muted,
          onPressed: onImport,
        ),
      ),
    );
  }
}
