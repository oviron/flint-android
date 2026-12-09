import 'package:flint/enum/enum.dart';
import 'package:flint/library/model.dart';
import 'package:flint/library/providers.dart';
import 'package:flint/providers/config.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The first libmihomo-android release on mihomo v1.19.31, which brought the
/// `mips` stack. An older core takes `mips` as an unknown stack and quietly
/// runs `system`.
const _mipsSince = [0, 3, 4];

/// Whether the core of libmihomo-android [libVersion] («v0.3.16»,
/// «0.3.14-compat.2») has `mips`. A version that does not read as one is
/// taken as new: the app carries no core older than its pin.
bool coreHasMips(String? libVersion) {
  final match = RegExp(
    r'^v?(\d+)\.(\d+)\.(\d+)',
  ).firstMatch(libVersion?.trim() ?? '');
  if (match == null) return true;
  final parts = [for (var i = 1; i <= 3; i++) int.parse(match.group(i)!)];
  for (var i = 0; i < 3; i++) {
    if (parts[i] != _mipsSince[i]) return parts[i] > _mipsSince[i];
  }
  return true;
}

/// The stack the tunnel gets: the chosen one, or the default where the core
/// has no `mips`.
TunStack effectiveTunStack(TunStack chosen, {String? libVersion}) =>
    chosen == TunStack.mips && !coreHasMips(libVersion)
    ? TunStack.mixed
    : chosen;

/// The libmihomo-android version of the core that runs, or else of the one
/// that will: the selected one, or the APK's.
final coreLibVersionProvider = Provider<String?>((ref) {
  final bundled =
      (ref.watch(libraryBundledVersionsProvider).value ?? const {})[kLibMihomo];
  final running = ref.watch(runningCoreProvider).value;
  switch (running?.source) {
    case RunningCoreSource.selected:
      return libVersionFromDir(running!.selectedDir ?? '');
    case RunningCoreSource.bundled:
      return bundled;
    case RunningCoreSource.unknown:
    case null:
      final active =
          (ref.watch(activeLibraryDirsProvider).value ?? const {})[kLibMihomo];
      return active != null ? libVersionFromDir(active) : bundled;
  }
});

/// What the tunnel runs for the chosen stack with the current core.
final effectiveTunStackProvider = Provider<TunStack>((ref) {
  final chosen = ref.watch(
    patchClashConfigProvider.select((state) => state.tun.stack),
  );
  return effectiveTunStack(
    chosen,
    libVersion: ref.watch(coreLibVersionProvider),
  );
});
