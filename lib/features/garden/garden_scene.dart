import 'package:material_ui/material_ui.dart';

import '../../domain/garden.dart';
import '../../theme/tokens.dart';

/// The square garden map with owned decorations at their iOS positions.
class GardenScene extends StatelessWidget {
  const GardenScene({
    super.key,
    required this.catalog,
    required this.garden,
    required this.landCount,
  });

  final ShopCatalog catalog;
  final GardenState garden;
  final int landCount;

  @override
  Widget build(BuildContext context) {
    final sprites = catalog.items
        .where((i) => i.isBuilding
            ? i.id == garden.selectedBuildingId &&
                garden.ownedIds.contains(i.id)
            : garden.ownedIds.contains(i.id))
        .toList()
      ..sort((a, b) => a.layer.compareTo(b.layer));

    return Semantics(
      label: '我的花園插畫，有 $landCount 塊土地',
      child: AspectRatio(
        aspectRatio: 1,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: LayoutBuilder(builder: (context, c) {
            final side = c.maxWidth;
            return Stack(
              children: [
                Positioned.fill(
                    child: Image.asset(catalog.mapAsset, fit: BoxFit.cover)),
                for (final item in sprites)
                  Positioned(
                    left: (item.placement.x - item.placement.w / 2) * side,
                    top: (item.placement.y - item.placement.h / 2) * side,
                    width: item.placement.w * side,
                    height: item.placement.h * side,
                    child: _Grow(
                      key: ValueKey('sprite-${item.id}'),
                      child: Image.asset(item.asset, fit: BoxFit.contain),
                    ),
                  ),
                Positioned(
                  left: 14,
                  right: 14,
                  top: 14,
                  child: Row(
                    children: [
                      const _Capsule(text: '10 × 10'),
                      const Spacer(),
                      _Capsule(text: '$landCount 塊地', icon: Icons.eco),
                    ],
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

/// New sprites pop in like the iOS scale-and-fade transition.
class _Grow extends StatelessWidget {
  const _Grow({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeInOut,
      builder: (_, t, c) => Opacity(
          opacity: t, child: Transform.scale(scale: 0.86 + 0.14 * t, child: c)),
      child: child,
    );
  }
}

class _Capsule extends StatelessWidget {
  const _Capsule({required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: EcoColors.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: EcoColors.primaryDark),
            const SizedBox(width: 4),
          ],
          Text(text,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: EcoColors.primaryDark)),
        ],
      ),
    );
  }
}
