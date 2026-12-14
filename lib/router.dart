import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' show Widget;

import 'data/auth_service.dart';
import 'features/bus_trip/bus_trip_screen.dart';
import 'features/camera/capture_screen.dart';
import 'features/friends/friends_screen.dart';
import 'features/garden/garden_screen.dart';
import 'features/home/home_screen.dart';
import 'features/leaderboard/leaderboard_screen.dart';
import 'features/onboarding/baseline_screen.dart';
import 'features/onboarding/privacy_screen.dart';
import 'features/onboarding/sign_in_screen.dart';
import 'features/route/route_compare_screen.dart';
import 'features/shell/tab_shell.dart';
import 'features/shop/shop_screen.dart';
import 'features/trip/trip_done_screen.dart';
import 'features/walk/walk_trip_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/signin',
    // Every tab needs a signed-in user; deep links go through sign-in first.
    redirect: (_, state) {
      final path = state.uri.path;
      final open = path == '/signin' || path.startsWith('/onboarding');
      if (open || ref.read(authServiceProvider).currentUid != null) return null;
      return '/signin';
    },
    routes: [
      GoRoute(path: '/signin', builder: (_, _) => const SignInScreen()),
      GoRoute(
          path: '/onboarding/baseline',
          builder: (_, _) => const BaselineScreen()),
      GoRoute(
          path: '/onboarding/privacy',
          builder: (_, _) => const PrivacyScreen()),
      GoRoute(path: '/route', builder: (_, _) => const RouteCompareScreen()),
      GoRoute(path: '/trip/bus', builder: (_, _) => const BusTripScreen()),
      GoRoute(path: '/trip/walk', builder: (_, _) => const WalkTripScreen()),
      GoRoute(path: '/trip/done', builder: (_, _) => const TripDoneScreen()),
      GoRoute(
          path: '/camera/:kind',
          builder: (_, state) => CaptureScreen(
              kind: CaptureKind.values.asNameMap()[state.pathParameters['kind']] ??
                  CaptureKind.container)),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => TabShell(shell: shell),
        branches: [
          _tab('/home', const HomeScreen()),
          _tab('/garden', const GardenScreen()),
          _tab('/ranking', const LeaderboardScreen()),
          _tab('/friends', const FriendsScreen()),
          _tab('/shop', const ShopScreen()),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellBranch _tab(String path, Widget screen) => StatefulShellBranch(
    routes: [GoRoute(path: path, builder: (_, _) => screen)]);
