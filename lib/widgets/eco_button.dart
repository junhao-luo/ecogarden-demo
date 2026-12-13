import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

enum _EcoButtonKind { primary, secondary }

/// Pill button, 52 high, radius 26. Primary is sage on white text,
/// secondary is soft sage with dark sage text.
class EcoButton extends StatefulWidget {
  const EcoButton.primary(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.expand = true,
  }) : _kind = _EcoButtonKind.primary;

  const EcoButton.secondary(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.expand = true,
  }) : _kind = _EcoButtonKind.secondary;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Fill the available width, like the reference CTAs.
  final bool expand;
  final _EcoButtonKind _kind;

  static const double height = 52;

  @override
  State<EcoButton> createState() => _EcoButtonState();
}

class _EcoButtonState extends State<EcoButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final primary = widget._kind == _EcoButtonKind.primary;
    final enabled = widget.onPressed != null;
    final bg = primary ? EcoColors.primary : EcoColors.primarySoft;
    final fg = primary ? EcoColors.onPrimary : EcoColors.primaryDark;
    const radius = BorderRadius.all(Radius.circular(EcoRadii.button));

    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.icon != null) ...[
          Icon(widget.icon, size: 20, color: fg),
          const SizedBox(width: EcoSpacing.sm),
        ],
        Text(
          widget.label,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: fg,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );

    return AnimatedScale(
      scale: _pressed ? 0.97 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: AnimatedOpacity(
        opacity: enabled ? 1 : 0.45,
        duration: const Duration(milliseconds: 150),
        child: SizedBox(
          height: EcoButton.height,
          width: widget.expand ? double.infinity : null,
          child: Material(
            color: bg,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onPressed,
              onHighlightChanged: _setPressed,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: EcoSpacing.xl),
                child: Center(child: label),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
