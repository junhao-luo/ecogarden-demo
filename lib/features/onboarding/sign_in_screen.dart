import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';
import '../../widgets/eco_button.dart';
import '../garden/garden_controller.dart';
import '../missions/progress.dart';
import 'onboarding_draft.dart';

/// 登入: demo account (anonymous) or optional Google sign-in.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  bool _busy = false;

  Future<void> _continue(Future<String?> Function(AuthService) signIn) async {
    if (_busy) return;
    setState(() => _busy = true);
    final auth = ref.read(authServiceProvider);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final uid = await signIn(auth);
      if (!mounted) return;
      if (uid == null) {
        messenger.showSnackBar(const SnackBar(
            content: Text('無法使用 Google 登入，請改用示範帳號')));
        return;
      }
      ref
          .read(onboardingDraftProvider.notifier)
          .signedIn(uid, nickname: auth.displayName);
      ref.invalidate(gardenControllerProvider);
      ref.invalidate(progressProvider);
      final existing = await ref.read(repositoryProvider).profile();
      if (!mounted) return;
      context.go(existing != null && existing.consented
          ? '/home'
          : '/onboarding/baseline');
    } catch (_) {
      messenger.showSnackBar(
          const SnackBar(content: Text('登入失敗，請再試一次')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: EcoColors.background,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
        children: [
          const Icon(Icons.spa_outlined, size: 28, color: EcoColors.primary),
          Text('EcoGarden',
              textAlign: TextAlign.center,
              style: ecoWordmarkStyle(useGoogleFonts: EcoFontSwitch.of(context))),
          const SizedBox(height: EcoSpacing.xl),
          const _Hero(),
          const SizedBox(height: EcoSpacing.xl),
          Text('記錄每一次低碳通勤與自備杯具，換成花園裡的花草樹木。',
              textAlign: TextAlign.center, style: text.bodyMedium),
          const SizedBox(height: EcoSpacing.xxl),
          EcoButton.primary('以示範帳號開始',
              icon: Icons.eco_outlined,
              onPressed: _busy ? null : () => _continue((a) => a.signInDemo())),
          const SizedBox(height: EcoSpacing.md),
          EcoButton.secondary('使用 Google 登入',
              icon: Icons.login,
              onPressed:
                  _busy ? null : () => _continue((a) => a.signInGoogle())),
        ],
      ),
    );
  }
}

/// Hero card in the iOS app's style: soft sage gradient, rounded 25.
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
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
            child: Text('把綠色選擇\n種進你的花園',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: EcoColors.primaryDark,
                    fontWeight: FontWeight.w600)),
          ),
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.56),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.local_florist_outlined,
                size: 38, color: EcoColors.primary),
          ),
        ],
      ),
    );
  }
}
