/// Drops reads that began before what they read was replaced, such as a
/// group poll on the old config that answers after a new one is applied.
class ReadEpoch {
  int _epoch = 0;

  /// Starts a read; hand the token to [isCurrent] when it answers.
  int begin() => _epoch;

  /// What reads look at was replaced.
  void replace() => _epoch++;

  bool isCurrent(int token) => token == _epoch;
}
