import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// Phone frame plus the Demo Control Panel.
///
/// Width ≥ [wideBreakpoint]: phone centered on the left, panel docked right.
/// Narrower: phone fills the screen and the panel lives in a draggable
/// bottom sheet that peeks [peekHeight] px above the bottom edge.
class DemoLayout extends StatelessWidget {
  const DemoLayout({super.key, required this.phone, required this.panel});

  final Widget phone;
  final Widget panel;

  static const double wideBreakpoint = 900;
  static const double panelWidth = 380;
  static const double peekHeight = 76;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: EcoColors.background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= wideBreakpoint) {
            return _WideLayout(phone: phone, panel: panel);
          }
          return _NarrowLayout(
            phone: phone,
            panel: panel,
            height: constraints.maxHeight,
          );
        },
      ),
    );
  }
}

class _WideLayout extends StatelessWidget {
  const _WideLayout({required this.phone, required this.panel});

  final Widget phone;
  final Widget panel;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: phone),
        Padding(
          padding: const EdgeInsets.fromLTRB(0, EcoSpacing.xl, EcoSpacing.xl,
              EcoSpacing.xl),
          child: SizedBox(
            width: DemoLayout.panelWidth,
            child: _PanelSurface(
              borderRadius: const BorderRadius.all(Radius.circular(28)),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(EcoSpacing.xl),
                child: panel,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NarrowLayout extends StatelessWidget {
  const _NarrowLayout({
    required this.phone,
    required this.panel,
    required this.height,
  });

  final Widget phone;
  final Widget panel;
  final double height;

  @override
  Widget build(BuildContext context) {
    final peek = (DemoLayout.peekHeight / height).clamp(0.05, 0.5);
    return Stack(
      children: [
        Positioned.fill(
          bottom: DemoLayout.peekHeight - 20,
          child: phone,
        ),
        DraggableScrollableSheet(
          initialChildSize: peek,
          minChildSize: peek,
          maxChildSize: 0.85,
          snap: true,
          builder: (context, controller) => _PanelSurface(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
            child: ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(
                  EcoSpacing.lg, 0, EcoSpacing.lg, EcoSpacing.xl),
              children: [const _GrabHandle(), panel],
            ),
          ),
        ),
      ],
    );
  }
}

class _PanelSurface extends StatelessWidget {
  const _PanelSurface({required this.borderRadius, required this.child});

  final BorderRadius borderRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: EcoColors.surface,
        borderRadius: borderRadius,
        border: const Border.fromBorderSide(
          BorderSide(color: EcoColors.divider),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x184F6141),
            offset: Offset(0, -2),
            blurRadius: 20,
          ),
        ],
      ),
      child: ClipRRect(borderRadius: borderRadius, child: child),
    );
  }
}

class _GrabHandle extends StatelessWidget {
  const _GrabHandle();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 28,
      child: Center(
        child: SizedBox(
          width: 40,
          height: 4,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: EcoColors.divider,
              borderRadius: BorderRadius.all(Radius.circular(2)),
            ),
          ),
        ),
      ),
    );
  }
}
