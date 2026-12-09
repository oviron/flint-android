import 'dart:async';

import 'package:flint/common/common.dart';
import 'package:flint/core/core.dart';
import 'package:flint/enum/enum.dart';
import 'package:flint/l10n/l10n.dart';
import 'package:flint/models/models.dart';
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

/// Updates [items] with [fetch] (an error message, empty on success) and
/// returns the errors by database. Works on [container], not on a widget, so
/// leaving the page mid-download loses nothing. Only a full update moves the
/// auto-update clock, and only when something was updated: one database is
/// no reason to postpone the others, and a total failure (a blocked CDN)
/// retries next launch.
Future<List<String>> updateGeoDatabases(
  ProviderContainer container,
  List<GeoItem> items, {
  required Future<String> Function(GeoItem item) fetch,
  void Function(GeoItem item, DateTime at)? checked,
}) async {
  final errors = <String>[];
  var anyUpdated = false;
  await Future.wait(
    items.map((item) async {
      final key = isUpdatingProvider(item.updatingKey);
      if (container.read(key)) return;
      // Held until the download ends, so the busy mark outlives the page
      // and a second tap after coming back does not start it again.
      final hold = container.listen(key, (_, _) {});
      container.read(key.notifier).value = true;
      try {
        final message = await fetch(item);
        if (message.isEmpty) {
          anyUpdated = true;
          (checked ?? markGeoChecked)(item, DateTime.now());
        } else {
          errors.add('${item.label}: $message');
        }
      } catch (e) {
        errors.add('${item.label}: ${errorText(e)}');
      } finally {
        container.read(key.notifier).value = false;
        hold.close();
        container.invalidate(geoFileInfoProvider(item.fileName));
      }
    }),
  );
  final all = geoItems.every(items.contains);
  if (all && anyUpdated) {
    container
        .read(appSettingProvider.notifier)
        .update((s) => s.copyWith(lastGeoUpdate: DateTime.now()));
  }
  return errors;
}

/// Keeps when [item] was found up to date, which its file does not show.
void markGeoChecked(GeoItem item, DateTime at) =>
    unawaited(preferences.setGeoChecked(item.fileName, at));

Future<String> _fetchGeo(GeoItem item) => coreController.updateGeoData(
  UpdateGeoDataParams(geoName: item.fileName, geoType: item.label),
);

class _GeodataViewState extends ConsumerState<GeodataView> {
  Future<void> _run(List<GeoItem> items) async {
    final l = AppLocalizations.of(context);
    final errors = await updateGeoDatabases(
      ProviderScope.containerOf(context, listen: false),
      items,
      fetch: _fetchGeo,
    );
    if (!mounted) return;
    if (errors.isEmpty) {
      showIskraToast(context, l.setGeoUpdated);
    } else {
      showIskraToast(
        context,
        errors.join('\n'),
        icon: IskraIcons.error,
        tone: IskraTone.danger,
      );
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
    final anyBusy = geoItems.any(
      (item) => ref.watch(isUpdatingProvider(item.updatingKey)),
    );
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
            busy: anyBusy,
            onPressed: () => _run(geoItems),
          ),
        ],
      ),
      children: [
        SetHint(
          l.setGeodataHint,
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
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
                onUpdate: () => _run([item]),
              ),
          ],
        ),
        SetHint(
          source == null ? l.setGeoSourceMixed : l.setGeoSource(source),
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
        ),
      ],
    );
  }
}

class _GeoRow extends ConsumerWidget {
  final GeoItem item;
  final VoidCallback onTap;
  final VoidCallback onUpdate;

  const _GeoRow({
    required this.item,
    required this.onTap,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final info = ref.watch(geoFileInfoProvider(item.fileName)).value;
    final busy = ref.watch(isUpdatingProvider(item.updatingKey));
    final detail = info == null
        ? l.setGeoMissing
        : '${info.size.traffic.show} · ${info.lastModified.lastUpdateTimeDesc}';
    return IskraRow(
      icon: IskraIcons.database,
      title: item.label,
      subtitle: '${geoItemDescription(l, item)}\n$detail',
      onTap: onTap,
      trailing: IskraTrailing.widget(
        busy
            ? const SizedBox(
                width: 48,
                height: 48,
                child: Center(child: IskraSpinner(small: true)),
              )
            : IskraIconButton(
                icon: IskraIcons.refresh,
                tooltip: l.setGeoUpdate(item.label),
                variant: IskraIconButtonVariant.muted,
                onPressed: onUpdate,
              ),
      ),
    );
  }
}
