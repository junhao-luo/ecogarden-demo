import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/friends.dart';
import '../../domain/garden.dart';
import '../../theme/tokens.dart';
import '../../widgets/demo_label.dart';
import '../garden/garden_controller.dart';
import '../garden/garden_scene.dart';
import 'friends_controller.dart';

/// 好友 tab in the iOS FriendsView look. Friends are seeded 示意 data.
class FriendsScreen extends ConsumerStatefulWidget {
  const FriendsScreen({super.key});

  @override
  ConsumerState<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends ConsumerState<FriendsScreen> {
  final _search = TextEditingController();
  String _notice = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _add(Friend f) {
    ref.read(friendsControllerProvider.notifier).add(f);
    setState(() {
      _notice = '已加入 ${f.nickname}';
      _search.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(friendsControllerProvider).value;
    final snap = ref.watch(gardenControllerProvider).value;
    final profile = snap?.profile;
    final myCode = profile == null
        ? '------'
        : (profile.friendCode ?? friendCodeFor(profile.uid));
    final text = Theme.of(context).textTheme;
    final matches = state == null
        ? const <Friend>[]
        : state.suggestions.where((f) => f.matches(_search.text)).toList();

    return Scaffold(
      backgroundColor: EcoColors.background,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Row(children: [
            Expanded(child: Text('好友', style: text.headlineMedium)),
            const DemoLabel(),
          ]),
          const SizedBox(height: EcoSpacing.lg),
          _Section(children: [
            Row(children: [
              const Icon(Icons.person_add_alt_1,
                  size: 28, color: EcoColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('我的好友代碼', style: text.titleSmall),
                    SelectableText(myCode,
                        style: text.titleLarge?.copyWith(
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.w600,
                            letterSpacing: 2)),
                  ],
                ),
              ),
              const Icon(Icons.qr_code_2, size: 28, color: EcoColors.textMuted),
            ]),
          ]),
          _Header('加入好友'),
          _Section(children: [
            TextField(
              key: const ValueKey('friend-search'),
              controller: _search,
              onChanged: (_) => setState(() => _notice = ''),
              textCapitalization: TextCapitalization.characters,
              autocorrect: false,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: '搜尋名稱或好友代碼',
                border: InputBorder.none,
              ),
            ),
            if (_notice.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(_notice,
                    style:
                        text.bodySmall?.copyWith(color: EcoColors.primary)),
              ),
            if (matches.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text('找不到「${_search.text}」',
                    style: text.bodyMedium
                        ?.copyWith(color: EcoColors.textMuted)),
              )
            else
              for (final f in matches)
                _Row(
                  friend: f,
                  subtitle: '好友代碼 ${f.friendCode}',
                  trailing: FilledButton.icon(
                    key: ValueKey('add-${f.id}'),
                    onPressed: () => _add(f),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('加入'),
                    style: FilledButton.styleFrom(
                      backgroundColor: EcoColors.primary,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
          ]),
          _Header('好友花園'),
          _Section(
            key: const ValueKey('friend-garden-list'),
            children: [
              if (state == null || state.friends.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text('還沒有好友。搜尋並加入好友，一起看看彼此的花園。',
                      style: text.bodyMedium
                          ?.copyWith(color: EcoColors.textMuted)),
                )
              else
                for (final f in state.friends)
                  _Row(
                    friend: f,
                    subtitle: '${f.landCount} 塊土地',
                    onTap: snap == null
                        ? null
                        : () => _showGarden(context, f, snap.catalog),
                    trailing: TextButton.icon(
                      key: ValueKey('heart-${f.id}'),
                      onPressed: () => ref
                          .read(friendsControllerProvider.notifier)
                          .sendHeart(f.id),
                      icon: const Icon(Icons.favorite,
                          size: 18, color: Color(0xFFE0668A)),
                      label: Text('${f.hearts}',
                          style: const TextStyle(color: Color(0xFFE0668A))),
                    ),
                  ),
            ],
          ),
        ],
      ),
    );
  }

  void _showGarden(BuildContext context, Friend f, ShopCatalog catalog) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: EcoColors.background,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${f.nickname}的花園',
                style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: 12),
            SizedBox(
              height: 260,
              child: GardenScene(
                  catalog: catalog,
                  garden: GardenState.starter,
                  landCount: f.landCount),
            ),
            const SizedBox(height: 12),
            Text('土地 ${f.landCount} 塊 · 收到的愛心 ${f.hearts}',
                style: Theme.of(ctx).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
        child: Text(title,
            style: Theme.of(context)
                .textTheme
                .labelLarge
                ?.copyWith(color: EcoColors.textMuted)),
      );
}

class _Section extends StatelessWidget {
  const _Section({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
            color: EcoColors.surface,
            borderRadius: BorderRadius.circular(EcoRadii.card)),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children),
      );
}

class _Row extends StatelessWidget {
  const _Row(
      {required this.friend,
      required this.subtitle,
      required this.trailing,
      this.onTap});

  final Friend friend;
  final String subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Expanded(
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Row(children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: EcoColors.primarySoft,
                child: Text(friend.nickname.characters.first,
                    style: text.titleMedium
                        ?.copyWith(color: EcoColors.primaryDark)),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(friend.nickname, style: text.titleSmall),
                    Text(subtitle, style: text.bodySmall),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(Icons.chevron_right,
                    size: 18, color: EcoColors.textMuted),
            ]),
          ),
        ),
        trailing,
      ]),
    );
  }
}
