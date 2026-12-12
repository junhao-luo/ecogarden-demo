import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// White rounded card: radius 20, soft sage shadow, padding 16.
class EcoCard extends StatelessWidget {
  const EcoCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(EcoSpacing.lg),
    this.color = EcoColors.surface,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color color;

  static const _radius = BorderRadius.all(Radius.circular(EcoRadii.card));

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: _radius,
        boxShadow: EcoShadows.card,
      ),
      child: Material(
        color: color,
        borderRadius: _radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
