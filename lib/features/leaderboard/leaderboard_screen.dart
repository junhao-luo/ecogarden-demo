import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/leaderboard.dart';
import '../../domain/missions.dart';
import '../../theme/tokens.dart';
import '../../widgets/demo_label.dart';
import '../missions/progress.dart';

final leaderboardSeedProvider =
    FutureProvider<List<LeaderboardEntry>>((ref) => loadLeaderboardSeed());

/// 排行 tab: iOS RankingView look, ranked by passed actions this week.
class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seed = ref.watch(leaderboardSeedProvider).value;
    final p = ref.watch(progressProvider).value;
    final text = Theme.of(context).textTheme;
    if (seed == null || p == null) {
      return Scaffold(
          backgroundColor: EcoColors.background,
          body: Center(child: CircularProgressIndicator()));
    }
    final profile = p.profile;
    final me = profile != null && profile.onLeaderboard
        ? LeaderboardEntry(
            nickname: profile.nickname, actions: p.weeklyPassed, isMe: true)
        : null;
    final ranked = weeklyRanking(seed, me);
    final rest = ranked.skip(3).toList();

    return Scaffold(
      backgroundColor: EcoColors.background,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Text('本週排行', style: text.headlineMedium),
          const SizedBox(height: 4),
          Row(children: [
            Expanded(
              child: Text('以本週通過驗證的行動次數排列',
                  style: text.bodyMedium
                      ?.copyWith(color: EcoColors.textMuted)),
            ),
            const DemoLabel(text: '同學為示意'),
          ]),
          const SizedBox(height: 17),
          if (ranked.length >= 3)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: EcoColors.surface,
                  borderRadius: BorderRadius.circular(22)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(child: _Podium(entry: ranked[1], rank: 2)),
                  const SizedBox(width: 8),
                  Expanded(child: _Podium(entry: ranked[0], rank: 1)),
                  const SizedBox(width: 8),
                  Expanded(child: _Podium(entry: ranked[2], rank: 3)),
                ],
              ),
            ),
          const SizedBox(height: 17),
          ClipRRect(
            borderRadius: BorderRadius.circular(EcoRadii.card),
            child: ColoredBox(
              color: EcoColors.surface,
              child: Column(children: [
                for (var i = 0; i < rest.length; i++) ...[
                  _RankRow(entry: rest[i], rank: i + 4),
                  if (i < rest.length - 1)
                    Divider(
                        height: 1, indent: 62, color: EcoColors.divider),
                ],
              ]),
            ),
          ),
          if (me == null) ...[
            const SizedBox(height: 10),
            Text('你尚未加入排行榜（自願加入）',
                style: text.bodySmall?.copyWith(color: EcoColors.textMuted)),
          ],
          const SizedBox(height: EcoSpacing.xl),
          Text('成就', style: text.titleLarge),
          const SizedBox(height: EcoSpacing.md),
          for (final a in achievementsFor(p.all)) _AchievementTile(a),
        ],
      ),
    );
  }
}

const _accents = {
  1: Color(0xFFC49642),
  2: Color(0xFF8C948F),
  3: Color(0xFFAD6E4F),
};

class _Podium extends StatelessWidget {
  const _Podium({required this.entry, required this.rank});

  final LeaderboardEntry entry;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final accent = _accents[rank]!;
    final award = rank == 1 ? '櫻花拱門' : '噴泉造景';
    return Semantics(
      label: '第 $rank 名，${entry.nickname}，${entry.actions} 次，獎勵 $award',
      excludeSemantics: true,
      child: Column(
        key: ValueKey('podium-$rank'),
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(rank == 1 ? Icons.emoji_events : Icons.military_tech,
              color: accent, size: 24),
          const SizedBox(height: 5),
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: entry.isMe
                  ? EcoColors.primarySoft
                  : EcoColors.primarySoft.withValues(alpha: 0.6),
              border: Border.all(
                  color: entry.isMe ? EcoColors.primary : accent, width: 2),
            ),
            child: Text(entry.nickname.characters.first,
                style: text.titleMedium
                    ?.copyWith(color: EcoColors.primaryDark)),
          ),
          const SizedBox(height: 5),
          Text(entry.nickname,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.labelMedium?.copyWith(
                  color: EcoColors.primaryDark,
                  fontWeight: entry.isMe ? FontWeight.w700 : null)),
          Text('${entry.actions} 次',
              style: text.labelMedium?.copyWith(color: EcoColors.textMuted)),
          const SizedBox(height: 4),
          Container(
            height: rank == 1 ? 92 : (rank == 2 ? 72 : 62),
            width: double.infinity,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
              border: Border(top: BorderSide(color: accent, width: 4)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(rank == 1 ? Icons.local_florist : Icons.water,
                    size: 14, color: accent),
                Text(award,
                    style: text.labelSmall
                        ?.copyWith(fontWeight: FontWeight.w600)),
                Text('第 $rank 名',
                    style: text.labelSmall
                        ?.copyWith(color: EcoColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({required this.entry, required this.rank});

  final LeaderboardEntry entry;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      key: entry.isMe ? const ValueKey('rank-me') : null,
      color: entry.isMe ? EcoColors.primarySoft : null,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
      child: Row(children: [
        SizedBox(
            width: 34,
            child: Text('$rank',
                textAlign: TextAlign.center, style: text.titleSmall)),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(entry.nickname,
                  style: text.bodyMedium?.copyWith(
                      fontWeight: entry.isMe ? FontWeight.w600 : null)),
              if (entry.isMe)
                Text('本週累積',
                    style:
                        text.labelSmall?.copyWith(color: EcoColors.textMuted)),
            ],
          ),
        ),
        Text('${entry.actions} 次',
            style: text.titleSmall?.copyWith(
                color: entry.isMe ? EcoColors.primary : EcoColors.text)),
      ]),
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile(this.a);

  final Achievement a;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final done = a.unit == 'kg' ? a.done.toStringAsFixed(1) : '${a.done}';
    return Container(
      key: ValueKey('achievement-${a.id}'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: EcoColors.surface,
          borderRadius: BorderRadius.circular(EcoRadii.card)),
      child: Row(children: [
        Icon(a.isDone ? Icons.workspace_premium : Icons.lock_outline,
            color: a.isDone ? EcoColors.gold : EcoColors.textMuted),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(a.title, style: text.titleSmall),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: a.done / a.target,
                  minHeight: 6,
                  color: EcoColors.primary,
                  backgroundColor: EcoColors.primarySoft,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text('$done/${a.target} ${a.unit}', style: text.labelLarge),
      ]),
    );
  }
}
