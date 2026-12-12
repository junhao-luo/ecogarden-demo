import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// Small capsule tag. Defaults to `示意` (illustrative data).
/// Use `DemoLabel(text: '離線模式')` for the offline-mode chip.
class DemoLabel extends StatelessWidget {
  const DemoLabel({super.key, this.text = '示意'});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: const BoxDecoration(
        color: EcoColors.primarySoft,
        borderRadius: BorderRadius.all(Radius.circular(999)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          height: 1.4,
          fontWeight: FontWeight.w500,
          color: EcoColors.textMuted,
        ),
      ),
    );
  }
}
