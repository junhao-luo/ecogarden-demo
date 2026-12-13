/// Points rules from CLAUDE.md: fixed per action, daily cap 200.
library;

import 'models.dart';

class PointsRules {
  const PointsRules();

  static const perAction = {
    ActionKind.walk: 20,
    ActionKind.bus: 40,
    ActionKind.container: 15,
    ActionKind.tumbler: 15,
  };
  static const dailyCap = 200;

  /// Only a pass earns points; the total for the day never exceeds [dailyCap].
  int award({
    required ActionKind kind,
    required Verdict verdict,
    required int pointsAlreadyToday,
  }) {
    if (verdict != Verdict.pass) return 0;
    final room = dailyCap - pointsAlreadyToday;
    if (room <= 0) return 0;
    final base = perAction[kind]!;
    return base < room ? base : room;
  }
}
