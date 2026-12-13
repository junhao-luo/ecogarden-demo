import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/garden.dart';
import '../../theme/tokens.dart';
import 'garden_controller.dart';
import 'garden_scene.dart';

/// 我的花園: map, building style, metrics and collection (iOS GardenView).
class GardenScreen extends ConsumerWidget {
  const GardenScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(gardenControllerProvider);
    return Scaffold(
      backgroundColor: EcoColors.background,
      body: snap.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('花園載入失敗：$e')),
        data: (s) => _GardenBody(s),
      ),
    );
  }
}

class _GardenBody extends ConsumerWidget {
  const _GardenBody(this.s);

  final GardenSnapshot s;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final buildings = s.ownedItems.where((i) => i.isBuilding).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text('我的花園', style: text.headlineMedium),
        const SizedBox(height: EcoSpacing.lg),
        GardenScene(
            catalog: s.catalog, garden: s.garden, landCount: s.landCount),
        if (buildings.length > 1) ...[
          const SizedBox(height: EcoSpacing.lg),
          _BuildingPicker(
            styles: buildings,
            selected: s.garden.selectedBuildingId,
            onSelect: (id) =>
                ref.read(gardenControllerProvider.notifier).selectBuilding(id),
          ),
        ],
        const SizedBox(height: EcoSpacing.lg),
        Row(
          children: [
            _Metric(
                title: '土地', value: '${s.landCount}', suffix: '塊',
                icon: Icons.grid_view_rounded),
            const SizedBox(width: 10),
            _Metric(
                title: '可用綠幣', value: '${s.balance}', suffix: '',
                icon: Icons.eco),
            const SizedBox(width: 10),
            _Metric(
                title: '累積綠幣', value: '${s.lifetimePoints}', suffix: '',
                icon: Icons.trending_up),
          ],
        ),
        const SizedBox(height: EcoSpacing.xl),
        Text('花園收藏', style: text.titleLarge),
        const SizedBox(height: EcoSpacing.md),
        if (s.ownedItems.isEmpty)
          const _EmptyCollection()
        else
          for (final item in s.ownedItems) ...[
            _OwnedRow(item),
            const SizedBox(height: EcoSpacing.sm),
          ],
      ],
    );
  }
}

class _BuildingPicker extends StatelessWidget {
  const _BuildingPicker(
      {required this.styles, required this.selected, required this.onSelect});

  final List<ShopItem> styles;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: EcoColors.surface, borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('建築風格', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final b in styles)
                ChoiceChip(
                  label: Text(b.name),
                  selected: b.id == selected,
                  showCheckmark: false,
                  selectedColor: EcoColors.primary,
                  labelStyle: TextStyle(
                      color: b.id == selected
                          ? Colors.white
                          : EcoColors.primaryDark),
                  onSelected: (_) => onSelect(b.id),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(
      {required this.title,
      required this.value,
      required this.suffix,
      required this.icon});

  final String title, value, suffix;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
            color: EcoColors.surface, borderRadius: BorderRadius.circular(17)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: EcoColors.primary),
            const SizedBox(height: 8),
            Text.rich(TextSpan(children: [
              TextSpan(text: value, style: text.titleLarge),
              if (suffix.isNotEmpty)
                TextSpan(text: ' $suffix', style: text.bodySmall),
            ])),
            Text(title, style: text.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _EmptyCollection extends StatelessWidget {
  const _EmptyCollection();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
          color: EcoColors.surface, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 20,
            backgroundColor: EcoColors.primarySoft,
            child: Icon(Icons.auto_awesome, color: EcoColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text('完成減碳行動，或到商店添購花園裝飾。',
                style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }
}

class _OwnedRow extends StatelessWidget {
  const _OwnedRow(this.item);

  final ShopItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: EcoColors.surface, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
                color: EcoColors.primarySoft,
                borderRadius: BorderRadius.circular(12)),
            child: Image.asset(item.asset),
          ),
          const SizedBox(width: 11),
          Expanded(
              child: Text(item.name,
                  style: Theme.of(context).textTheme.titleSmall)),
          const Icon(Icons.check_circle, color: EcoColors.primary),
        ],
      ),
    );
  }
}
