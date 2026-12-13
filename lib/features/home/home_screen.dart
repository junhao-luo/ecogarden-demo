import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../domain/points.dart';
import '../../theme/tokens.dart';
import '../../widgets/points_chip.dart';
import '../garden/garden_controller.dart';
import '../missions/missions_card.dart';

const _actions = [
  (ActionKind.tumbler, '環保杯', Icons.local_cafe_outlined),
  (ActionKind.container, '環保餐盒', Icons.takeout_dining_outlined),
  (ActionKind.bus, '搭公車', Icons.directions_bus_outlined),
  (ActionKind.walk, '步行', Icons.directions_walk),
];

/// 拍照 tab: the home screen in the iOS CaptureView look.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(gardenControllerProvider).value;
    final text = Theme.of(context).textTheme;
    final cards = [
      for (final (kind, label, icon) in _actions)
        _ActionCard(
          label: label,
          icon: icon,
          impact: kind == ActionKind.bus || kind == ActionKind.walk
              ? '驗證後獲得 ${PointsRules.perAction[kind]} 綠幣'
              : '拍照獲得 ${PointsRules.perAction[kind]} 綠幣',
          onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('請用 Demo 控制面板進入這一步'))),
        ),
    ];
    return Scaffold(
      backgroundColor: EcoColors.background,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Row(
            children: [
              Expanded(child: Text('拍照記錄', style: text.headlineMedium)),
              PointsChip(snap?.balance ?? 0),
            ],
          ),
          if (snap?.profile != null)
            Text('Hi, ${snap!.profile!.nickname}', style: text.bodyMedium),
          const SizedBox(height: EcoSpacing.lg),
          const _Hero(),
          const SizedBox(height: EcoSpacing.xl),
          const MissionsCard(),
          const SizedBox(height: EcoSpacing.xl),
          Text('記錄一項行動', style: text.titleLarge),
          const SizedBox(height: EcoSpacing.md),
          Row(
            children: [
              Expanded(child: cards[0]),
              const SizedBox(width: 12),
              Expanded(child: cards[1]),
            ],
          ),
          const SizedBox(height: 12),
          cards[2],
          const SizedBox(height: 12),
          cards[3],
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final ink = EcoColors.primaryDark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFEDEBD4), Color(0xFFDBE0BF)],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('把綠色選擇\n種進你的花園',
                    style: text.headlineSmall
                        ?.copyWith(color: ink, fontWeight: FontWeight.w600)),
                const SizedBox(height: 10),
                Text('為環保行動拍照，立即獲得綠幣。',
                    style: text.bodyMedium
                        ?.copyWith(color: ink.withValues(alpha: 0.78))),
                const SizedBox(height: 6),
                Row(children: [
                  Icon(Icons.shield_outlined, size: 14, color: ink),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text('只使用相機，不會開啟圖庫',
                        style: text.labelMedium?.copyWith(color: ink)),
                  ),
                ]),
              ],
            ),
          ),
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.56),
                shape: BoxShape.circle),
            child: const Icon(Icons.camera_outlined,
                size: 38, color: EcoColors.primary),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.label,
    required this.icon,
    required this.impact,
    required this.onTap,
  });

  final String label, impact;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: EcoColors.surface,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                    color: EcoColors.primarySoft,
                    borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, color: EcoColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: text.titleSmall),
                    Text(impact, style: text.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.photo_camera_outlined,
                  size: 18, color: EcoColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
