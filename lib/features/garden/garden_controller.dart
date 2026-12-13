import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/auth_service.dart';
import '../../data/eco_repository.dart';
import '../../domain/garden.dart';

/// Profile + garden + shop catalog, everything the garden tabs show.
class GardenSnapshot {
  const GardenSnapshot(
      {required this.profile, required this.garden, required this.catalog});

  final UserProfile? profile;
  final GardenState garden;
  final ShopCatalog catalog;

  int get lifetimePoints => profile?.points ?? 0;
  int get balance => garden.balance(lifetimePoints);
  int get landCount => GardenState.landCount(lifetimePoints);

  List<ShopItem> get ownedItems =>
      catalog.items.where((i) => garden.ownedIds.contains(i.id)).toList();

  GardenSnapshot withGarden(GardenState g) =>
      GardenSnapshot(profile: profile, garden: g, catalog: catalog);
}

class GardenController extends AsyncNotifier<GardenSnapshot> {
  EcoRepository get _repo => ref.read(repositoryProvider);

  @override
  Future<GardenSnapshot> build() async {
    final repo = ref.watch(repositoryProvider);
    final catalog = await ShopCatalog.load();
    final profile = await repo.profile();
    final json = await repo.garden();
    return GardenSnapshot(
      profile: profile,
      garden: json == null ? GardenState.starter : GardenState.fromJson(json),
      catalog: catalog,
    );
  }

  /// Throws [StateError] when already owned or not affordable.
  Future<void> buy(ShopItem item) async {
    final s = state.requireValue;
    final next = s.garden.buy(item, lifetimePoints: s.lifetimePoints);
    await _repo.saveGarden(next.toJson());
    state = AsyncData(s.withGarden(next));
  }

  Future<void> selectBuilding(String id) async {
    final s = state.requireValue;
    final next = s.garden.selectBuilding(id);
    await _repo.saveGarden(next.toJson());
    state = AsyncData(s.withGarden(next));
  }
}

final gardenControllerProvider =
    AsyncNotifierProvider<GardenController, GardenSnapshot>(
        GardenController.new);
