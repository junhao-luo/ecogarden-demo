import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/garden.dart';
import '../../theme/tokens.dart';
import '../garden/garden_controller.dart';

/// 商店: buy garden decorations with 綠幣 (iOS ShopView).
class ShopScreen extends ConsumerWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(gardenControllerProvider);
    return Scaffold(
      backgroundColor: EcoColors.background,
      body: snap.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('商店載入失敗：$e')),
        data: (s) => _ShopBody(s),
      ),
    );
  }
}

class _ShopBody extends ConsumerWidget {
  const _ShopBody(this.s);

  final GardenSnapshot s;

  Future<void> _buy(BuildContext context, WidgetRef ref, ShopItem item) async {
    if (s.balance < item.price) {
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('綠幣不足'),
          content: const Text('完成更多減碳行動後，就能購買這件裝飾。'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c), child: const Text('好'))
          ],
        ),
      );
      return;
    }
    await ref.read(gardenControllerProvider.notifier).buy(item);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text('商店', style: text.headlineMedium),
        const SizedBox(height: EcoSpacing.lg),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('讓花園更像你的樣子', style: text.titleLarge),
                  const SizedBox(height: 4),
                  Text('用減碳累積的綠幣添購裝飾', style: text.bodyMedium),
                ],
              ),
            ),
            Container(
              key: const ValueKey('shop-balance'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                  color: EcoColors.primarySoft,
                  borderRadius: BorderRadius.circular(99)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.eco, size: 16, color: EcoColors.primary),
                  const SizedBox(width: 4),
                  Text('${s.balance}',
                      style: text.titleSmall
                          ?.copyWith(color: EcoColors.primaryDark)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 19),
        for (final item in s.catalog.items) ...[
          _ShopCard(
            item: item,
            owned: s.garden.ownedIds.contains(item.id),
            canAfford: s.balance >= item.price,
            onBuy: () => _buy(context, ref, item),
          ),
          const SizedBox(height: 12),
        ],
        if (s.garden.ownedIds.isNotEmpty)
          Text('已購買的裝飾會顯示在「我的花園」裡。', style: text.bodySmall),
      ],
    );
  }
}

class _ShopCard extends StatelessWidget {
  const _ShopCard({
    required this.item,
    required this.owned,
    required this.canAfford,
    required this.onBuy,
  });

  final ShopItem item;
  final bool owned;
  final bool canAfford;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      height: 105,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: EcoColors.surface, borderRadius: BorderRadius.circular(22)),
      child: Row(
        children: [
          Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
                color: EcoColors.primarySoft.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(19)),
            padding: const EdgeInsets.all(3),
            child: Image.asset(item.asset, fit: BoxFit.contain),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(item.name, style: text.titleMedium),
                Text(item.isBuilding ? '花園建築' : '花園裝飾',
                    style: text.bodySmall),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.eco, size: 14, color: EcoColors.primary),
                  const SizedBox(width: 3),
                  Text('${item.price}',
                      style: text.labelMedium
                          ?.copyWith(color: EcoColors.primary)),
                ]),
              ],
            ),
          ),
          Opacity(
            opacity: !owned && !canAfford ? 0.55 : 1,
            child: FilledButton(
              key: ValueKey('buy-${item.id}'),
              style: FilledButton.styleFrom(
                backgroundColor:
                    owned ? EcoColors.primarySoft : EcoColors.primary,
                foregroundColor: owned ? EcoColors.primary : Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                minimumSize: const Size(0, 36),
                shape: const StadiumBorder(),
              ),
              onPressed: owned ? null : onBuy,
              child: Text(owned ? '已擁有' : '購買'),
            ),
          ),
        ],
      ),
    );
  }
}
