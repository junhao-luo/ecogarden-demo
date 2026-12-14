import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../theme/tokens.dart';
import '../../widgets/eco_button.dart';

/// Bottom sheet after the shutter: verdict, points and the reason.
Future<void> showResultSheet(
  BuildContext context, {
  required Verdict verdict,
  required String reason,
  int points = 0,
  String? title,
}) {
  final text = Theme.of(context).textTheme;
  final (label, icon, color) = switch (verdict) {
    Verdict.pass => ('驗證通過', Icons.check_circle, EcoColors.primary),
    Verdict.pending => ('待人工確認', Icons.hourglass_top, EcoColors.gold),
    Verdict.reject => ('未通過', Icons.cancel, EcoColors.danger),
  };
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: EcoColors.surface,
    isDismissible: false,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: color),
          const SizedBox(height: 8),
          Text(title ?? label,
              key: const ValueKey('result-title'),
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
          if (verdict == Verdict.pass && points > 0) ...[
            const SizedBox(height: 6),
            Text('+$points 點',
                style: text.headlineMedium?.copyWith(
                    color: EcoColors.primary, fontWeight: FontWeight.w800)),
          ],
          const SizedBox(height: 8),
          Text(reason,
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(color: EcoColors.textMuted)),
          const SizedBox(height: 20),
          EcoButton.primary('完成',
              key: const ValueKey('result-done'),
              onPressed: () => Navigator.of(ctx).pop()),
        ],
      ),
    ),
  );
}
