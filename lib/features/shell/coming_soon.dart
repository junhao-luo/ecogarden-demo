import 'package:material_ui/material_ui.dart';

import '../../theme/tokens.dart';
import '../../widgets/demo_label.dart';

/// Placeholder for a tab a later task fills in.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EcoColors.background,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: EcoSpacing.lg),
          const Align(
              alignment: Alignment.centerLeft,
              child: DemoLabel(text: '製作中')),
        ],
      ),
    );
  }
}
