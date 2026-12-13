import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app.dart';
import 'features/onboarding/baseline_screen.dart';
import 'features/onboarding/privacy_screen.dart';
import 'features/onboarding/sign_in_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/signin',
    routes: [
      GoRoute(path: '/signin', builder: (_, _) => const SignInScreen()),
      GoRoute(
          path: '/onboarding/baseline',
          builder: (_, _) => const BaselineScreen()),
      GoRoute(
          path: '/onboarding/privacy',
          builder: (_, _) => const PrivacyScreen()),
      GoRoute(path: '/home', builder: (_, _) => const PreviewHome()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
