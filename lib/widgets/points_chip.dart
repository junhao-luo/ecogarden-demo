import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

final _thousands = NumberFormat('#,##0', 'en_US');

/// Leaf + points with a thousands separator, e.g. 🍃 3,280.
///
/// The leaf is an icon rather than the emoji so it matches the reference
/// art and renders without fetching an emoji font.
class PointsChip extends StatelessWidget {
  const PointsChip(this.points, {super.key});

  final int points;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${_thousands.format(points)} 點',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 7, 14, 7),
        decoration: const BoxDecoration(
          color: EcoColors.surface,
          borderRadius: BorderRadius.all(Radius.circular(999)),
          boxShadow: EcoShadows.card,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.eco, size: 18, color: EcoColors.primary),
            const SizedBox(width: 6),
            Text(
              _thousands.format(points),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: EcoColors.primaryDark,
                fontFeatures: EcoText.tabular,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
