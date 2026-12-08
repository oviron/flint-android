import 'package:flint/profile_routing/profile_problem.dart';

/// Writes a profile file only if the core takes the file, the config built
/// from it (the file plus overrides, script and app settings) and, for the
/// active profile, actually starts it. A file the core takes can still build
/// a config it refuses or fail to start (no working node): then the previous
/// text is put back and, when it was applied, applied again, so the VPN keeps
/// running the profile it had. A file changed on disk since it was read (a
/// subscription update meanwhile) is not overwritten.
///
/// Returns the reason it was not written, or null when [next] was written.
/// A rollback puts [previous] back only while the file is still [next];
/// otherwise the newer file stays and [keptNewer] says so.
/// [validate] and [validateBuilt] return '' when the core accepts and may
/// throw, as may [build], which builds from the file as written. The core
/// only finds a [ProfileProblem] on a start, so the built config is searched
/// for one first, whether the profile runs or not. [apply] is null for a
/// profile that is not running and returns whether the start worked.
Future<String?> checkedProfileWrite({
  required String previous,
  required String next,
  required Future<String> Function() read,
  required Future<String> Function(String text) validate,
  required Future<void> Function(String text) write,
  required Future<Map<dynamic, dynamic>> Function() build,
  required String Function(ProfileProblem problem) describe,
  required Future<String> Function(Map<dynamic, dynamic> config) validateBuilt,
  Future<bool> Function()? apply,
  required String changedMeanwhile,
  required String applyRefused,
  required String keptNewer,
}) async {
  final String error;
  try {
    error = await validate(next);
  } catch (e) {
    return '$e';
  }
  if (error.isNotEmpty) return error;
  if (await read() != previous) return changedMeanwhile;
  await write(next);
  final built = await configRefusal(
    build: build,
    describe: describe,
    validate: validateBuilt,
  );
  if (built.isNotEmpty) {
    if (await read() != next) return keptNewer;
    await write(previous);
    return built;
  }
  if (apply == null || await apply()) return null;
  // Put back only what this save wrote: a file updated since (a
  // subscription update during the apply) is newer than both and stays.
  if (await read() != next) return keptNewer;
  await write(previous);
  await apply();
  return applyRefused;
}

/// Why the config [build] gives would not start, or '': a [ProfileProblem],
/// the core's verdict, or a failure to build it (a script error).
Future<String> configRefusal({
  required Future<Map<dynamic, dynamic>> Function() build,
  required String Function(ProfileProblem problem) describe,
  required Future<String> Function(Map<dynamic, dynamic> config) validate,
}) async {
  try {
    final config = await build();
    final problem = firstProfileProblem(config);
    return problem == null ? await validate(config) : describe(problem);
  } catch (e) {
    return '$e';
  }
}

/// Applies a stored change; if [apply] reports the profile did not start,
/// [revert] puts the previous state back and [applyAgain] runs it, so the
/// VPN keeps going on what worked. True when the change runs.
Future<bool> applyOrRevert({
  required Future<bool> Function() apply,
  required Future<void> Function() revert,
  required Future<void> Function() applyAgain,
}) async {
  if (await apply()) return true;
  await revert();
  await applyAgain();
  return false;
}
