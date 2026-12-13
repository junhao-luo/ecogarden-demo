import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models.dart';

/// Answers collected across the onboarding screens before the profile is saved.
class OnboardingDraft {
  const OnboardingDraft({this.uid, this.nickname = 'Penny', this.baseline});

  final String? uid;
  final String nickname;
  final TransportMode? baseline;

  OnboardingDraft copyWith(
          {String? uid, String? nickname, TransportMode? baseline}) =>
      OnboardingDraft(
        uid: uid ?? this.uid,
        nickname: nickname ?? this.nickname,
        baseline: baseline ?? this.baseline,
      );
}

class OnboardingDraftNotifier extends Notifier<OnboardingDraft> {
  @override
  OnboardingDraft build() => const OnboardingDraft();

  void signedIn(String uid, {String? nickname}) =>
      state = state.copyWith(uid: uid, nickname: nickname);

  void choose(TransportMode mode) => state = state.copyWith(baseline: mode);
}

final onboardingDraftProvider =
    NotifierProvider<OnboardingDraftNotifier, OnboardingDraft>(
        OnboardingDraftNotifier.new);
