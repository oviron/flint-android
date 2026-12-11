import 'package:flint/common/error_text.dart';
import 'package:flint/profile_routing/override_targets.dart';
import 'package:flint/profile_routing/profile_problem.dart';

/// Reads the rules of the config built for the core, and the exit group an
/// Override rule sent via VPN went to there; a message refuses the edit.
typedef CoreRulesCheck =
    String? Function(List<String> coreRules, String? exitGroup);

/// What [check] says of the built [config].
String? checkCoreRules(Map<dynamic, dynamic> config, CoreRulesCheck check) =>
    check([
      for (final rule in config['rules'] as List? ?? const []) '$rule',
    ], exitGroupOfConfig(config));

/// Why the config [build] gives would not start, or '': a [ProfileProblem]
/// (its filters checked by [checkFilter]), the core's verdict, or a failure
/// to build it (a script error).
Future<String> configRefusal({
  required Future<Map<dynamic, dynamic>> Function() build,
  required String Function(ProfileProblem problem) describe,
  required Future<String> Function(Map<dynamic, dynamic> config) validate,
  required FilterCheck checkFilter,
}) async {
  try {
    final config = await build();
    final problem = await firstProfileProblem(config, checkFilter);
    return problem == null ? await validate(config) : describe(problem);
  } catch (e) {
    return errorText(e);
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
