/// Monotonic unique ID generator for local records.
class IdGenerator {
  IdGenerator._();

  static int _counter = 0;

  /// Generates a unique ID with the given [prefix].
  static String next(String prefix) {
    _counter++;
    final int micros = DateTime.now().microsecondsSinceEpoch;
    return '${prefix}_${micros}_$_counter';
  }
}
