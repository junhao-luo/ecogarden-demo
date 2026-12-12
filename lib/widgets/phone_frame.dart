import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// A phone-shaped container with an iOS-like status bar showing `9:41`.
///
/// When there is room it draws a 390×844 device (scaled down to fit the
/// height). On narrow screens it goes full-bleed, so the demo looks like
/// the real app on a real phone.
class PhoneFrame extends StatelessWidget {
  const PhoneFrame({super.key, required this.child});

  final Widget child;

  static const double width = 390;
  static const double height = 844;

  /// Below this width the frame drops its bezel and fills the screen.
  static const double bareBelowWidth = 430;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < bareBelowWidth) {
          return ColoredBox(
            color: EcoColors.surface,
            child: Column(
              children: [
                const _StatusBar(),
                Expanded(child: child),
              ],
            ),
          );
        }
        return Center(
          child: FittedBox(
            fit: BoxFit.contain,
            child: Padding(
              padding: const EdgeInsets.all(EcoSpacing.xl),
              child: _Device(child: child),
            ),
          ),
        );
      },
    );
  }
}

class _Device extends StatelessWidget {
  const _Device({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    const outer = BorderRadius.all(Radius.circular(EcoRadii.phone));
    return Container(
      width: PhoneFrame.width,
      height: PhoneFrame.height,
      decoration: const BoxDecoration(
        color: EcoColors.surface,
        borderRadius: outer,
        border: Border.fromBorderSide(
          BorderSide(color: Color(0xFFE9E5D8), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x1A4F6141),
            offset: Offset(0, 24),
            blurRadius: 48,
            spreadRadius: -12,
          ),
          BoxShadow(
            color: Color(0x0F4F6141),
            offset: Offset(0, 2),
            blurRadius: 6,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: outer,
        child: Column(
          children: [
            const _StatusBar(),
            Expanded(child: child),
            const _HomeIndicator(),
          ],
        ),
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 44,
      child: Padding(
        padding: EdgeInsets.fromLTRB(32, 12, 26, 0),
        child: Row(
          children: [
            Text(
              '9:41',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: EcoColors.text,
                fontFeatures: EcoText.tabular,
              ),
            ),
            Spacer(),
            Icon(Icons.signal_cellular_alt, size: 17, color: EcoColors.text),
            SizedBox(width: 4),
            Icon(Icons.wifi, size: 17, color: EcoColors.text),
            SizedBox(width: 4),
            Icon(Icons.battery_full, size: 19, color: EcoColors.text),
          ],
        ),
      ),
    );
  }
}

class _HomeIndicator extends StatelessWidget {
  const _HomeIndicator();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 28,
      child: Center(
        child: SizedBox(
          width: 134,
          height: 5,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: EcoColors.text,
              borderRadius: BorderRadius.all(Radius.circular(3)),
            ),
          ),
        ),
      ),
    );
  }
}
