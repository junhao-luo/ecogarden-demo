import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/friends.dart';

class FriendsState {
  const FriendsState({required this.friends, required this.suggestions});

  final List<Friend> friends, suggestions;
}

/// In-memory friends list (示意). Nothing is written to Firestore.
class FriendsController extends AsyncNotifier<FriendsState> {
  @override
  Future<FriendsState> build() async {
    final seed = await FriendsSeed.load();
    return FriendsState(friends: seed.friends, suggestions: seed.suggestions);
  }

  void add(Friend f) {
    final s = state.requireValue;
    if (s.friends.any((x) => x.id == f.id)) return;
    state = AsyncData(FriendsState(
      friends: [...s.friends, f],
      suggestions: s.suggestions.where((x) => x.id != f.id).toList(),
    ));
  }

  void sendHeart(String id) {
    final s = state.requireValue;
    state = AsyncData(FriendsState(
      friends: [
        for (final f in s.friends) f.id == id ? f.withHearts(f.hearts + 1) : f
      ],
      suggestions: s.suggestions,
    ));
  }
}

final friendsControllerProvider =
    AsyncNotifierProvider<FriendsController, FriendsState>(
        FriendsController.new);
