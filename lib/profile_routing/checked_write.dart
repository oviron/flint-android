/// Writes a profile file only if the core takes both the file and the config
/// built from it (the file plus overrides, script and app settings). A file
/// the core takes can still build a config it refuses, e.g. an override rule
/// that points to a group the edit removed: then the previous text is put
/// back, so the next start or reconnect does not run into the refusal.
/// Returns the core's message, or null when [next] was written.
///
/// [validate] and [validateBuilt] return '' when the core accepts;
/// [validateBuilt] builds from the file as written.
Future<String?> checkedProfileWrite({
  required String previous,
  required String next,
  required Future<String> Function(String text) validate,
  required Future<void> Function(String text) write,
  required Future<String> Function() validateBuilt,
}) async {
  final error = await validate(next);
  if (error.isNotEmpty) return error;
  await write(next);
  final built = await validateBuilt();
  if (built.isEmpty) return null;
  await write(previous);
  return built;
}
