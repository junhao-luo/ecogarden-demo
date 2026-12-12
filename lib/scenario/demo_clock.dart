/// Simulated clock for the scripted day: Thursday 2026-12-17 (local time).
class DemoClock {
  DemoClock() : now = DateTime(2026, 12, 17, 7, 50);

  static final _hhmm = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$');

  DateTime now;

  /// Jump to `HH:MM` on the demo day. Throws [FormatException] otherwise.
  void jumpTo(String hhmm) {
    final m = _hhmm.firstMatch(hhmm);
    if (m == null) throw FormatException('Expected HH:MM', hhmm);
    now = DateTime(now.year, now.month, now.day, int.parse(m[1]!),
        int.parse(m[2]!));
  }
}
