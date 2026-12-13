import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/tokens.dart';

const _tabs = [
  (Icons.photo_camera_outlined, Icons.photo_camera, '拍照'),
  (Icons.eco_outlined, Icons.eco, '我的花園'),
  (Icons.bar_chart_outlined, Icons.bar_chart, '排行'),
  (Icons.people_outline, Icons.people, '好友'),
  (Icons.shopping_basket_outlined, Icons.shopping_basket, '商店'),
];

/// Bottom tabs like the iOS app: 拍照 我的花園 排行 好友 商店.
class TabShell extends StatelessWidget {
  const TabShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EcoColors.background,
      body: shell,
      bottomNavigationBar: NavigationBar(
        backgroundColor: EcoColors.background,
        indicatorColor: EcoColors.primarySoft,
        height: 64,
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: [
          for (final (icon, selected, label) in _tabs)
            NavigationDestination(
              icon: Icon(icon, color: EcoColors.textMuted),
              selectedIcon: Icon(selected, color: EcoColors.primary),
              label: label,
            ),
        ],
      ),
    );
  }
}
