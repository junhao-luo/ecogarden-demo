import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/auth_service.dart';
import '../../data/eco_repository.dart';
import '../../theme/tokens.dart';
import '../../widgets/eco_button.dart';
import '../garden/garden_controller.dart';
import '../missions/progress.dart';
import 'onboarding_draft.dart';

const _points = [
  (Icons.phonelink_lock_outlined, '定位軌跡只在手機上處理'),
  (Icons.location_off_outlined, '好友看不到你的位置'),
  (Icons.photo_camera_outlined, '照片驗證後即刪除，只保留比對用的雜湊值'),
  (Icons.pause_circle_outline, '可隨時暫停定位、刪除資料'),
];

/// 定位與隱私: consent, then the profile is saved.
class PrivacyScreen extends ConsumerStatefulWidget {
  const PrivacyScreen({super.key});

  @override
  ConsumerState<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends ConsumerState<PrivacyScreen> {
  bool _autoDetect = true;
  bool _saving = false;

  Future<void> _agree() async {
    final draft = ref.read(onboardingDraftProvider);
    final uid = draft.uid;
    if (uid == null || draft.baseline == null) {
      context.go('/signin');
      return;
    }
    setState(() => _saving = true);
    await ref.read(repositoryProvider).saveProfile(UserProfile(
          uid: uid,
          nickname: draft.nickname,
          baseline: draft.baseline!,
          consented: true,
          points: 0,
          streakDays: 0,
          onLeaderboard: true,
        ));
    ref.invalidate(gardenControllerProvider);
    ref.invalidate(progressProvider);
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: EcoColors.background,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Row(
            children: [
              IconButton(
                tooltip: '返回',
                icon: const Icon(Icons.chevron_left),
                onPressed: () => context.go('/onboarding/baseline'),
              ),
              Expanded(
                child: Text('定位與隱私',
                    textAlign: TextAlign.center, style: text.headlineSmall),
              ),
              const SizedBox(width: 48),
            ],
          ),
          const SizedBox(height: EcoSpacing.lg),
          const Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: EcoColors.primarySoft,
              child: Icon(Icons.verified_user_outlined,
                  size: 48, color: EcoColors.primary),
            ),
          ),
          const SizedBox(height: EcoSpacing.xl),
          for (final (icon, label) in _points) ...[
            _PointCard(icon: icon, label: label),
            const SizedBox(height: EcoSpacing.md),
          ],
          Material(
            color: EcoColors.surface,
            borderRadius: BorderRadius.circular(EcoRadii.card),
            clipBehavior: Clip.antiAlias,
            child: SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              title: Text('允許行程自動辨識', style: text.titleSmall),
              value: _autoDetect,
              activeTrackColor: EcoColors.primary,
              onChanged: (v) => setState(() => _autoDetect = v),
            ),
          ),
          const SizedBox(height: EcoSpacing.xl),
          EcoButton.primary('同意並開始', onPressed: _saving ? null : _agree),
        ],
      ),
    );
  }
}

class _PointCard extends StatelessWidget {
  const _PointCard({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: EcoColors.surface,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: EcoColors.primarySoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: EcoColors.primary),
          ),
          const SizedBox(width: EcoSpacing.md),
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.titleSmall),
          ),
        ],
      ),
    );
  }
}
