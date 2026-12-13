import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Where a sprite sits on the square garden map, as fractions of its side:
/// centre ([x], [y]) and size ([w], [h]). Same numbers as the iOS app.
class Placement {
  const Placement(this.x, this.y, this.w, this.h);

  factory Placement.fromJson(Map<String, dynamic> j) => Placement(
      (j['x'] as num).toDouble(),
      (j['y'] as num).toDouble(),
      (j['w'] as num).toDouble(),
      (j['h'] as num).toDouble());

  final double x, y, w, h;
}

class ShopItem {
  const ShopItem({
    required this.id,
    required this.name,
    required this.asset,
    required this.price,
    required this.isBuilding,
    required this.placement,
    required this.layer,
  });

  factory ShopItem.fromJson(Map<String, dynamic> j) => ShopItem(
        id: j['id'] as String,
        name: j['name'] as String,
        asset: j['asset'] as String,
        price: (j['price'] as num).toInt(),
        isBuilding: j['isBuilding'] as bool,
        placement:
            Placement.fromJson(j['placement'] as Map<String, dynamic>),
        layer: (j['layer'] as num).toInt(),
      );

  final String id;
  final String name;
  final String asset;

  /// Price in points (綠幣).
  final int price;
  final bool isBuilding;
  final Placement placement;

  /// Draw order on the map; buildings (-1) go underneath.
  final int layer;
}

/// The shop's items, from `assets/data/shop_items.json` (shared with iOS).
class ShopCatalog {
  const ShopCatalog(this.items, {required this.mapAsset});

  static Future<ShopCatalog> load() async {
    final j = jsonDecode(
            await rootBundle.loadString('assets/data/shop_items.json'))
        as Map<String, dynamic>;
    return ShopCatalog(
      [
        for (final i in j['items'] as List)
          ShopItem.fromJson(i as Map<String, dynamic>)
      ],
      mapAsset: j['map'] as String,
    );
  }

  final List<ShopItem> items;
  final String mapAsset;

  ShopItem byId(String id) => items.firstWhere((i) => i.id == id);
}

/// The student's garden: what they own, the active building, what they spent.
/// Stored at `users/{uid}/garden/state` with the field names in [toJson].
class GardenState {
  const GardenState({
    this.ownedIds = const {},
    this.selectedBuildingId,
    this.spentPoints = 0,
  });

  factory GardenState.fromJson(Map<String, dynamic> j) => GardenState(
        ownedIds: {
          for (final id in (j['ownedDecorationIds'] as List? ?? const []))
            id as String
        },
        selectedBuildingId: j['selectedBuildingId'] as String?,
        spentPoints: (j['spentPoints'] as num?)?.toInt() ?? 0,
      );

  static const starter = GardenState();
  static const landEveryPoints = 100;

  final Set<String> ownedIds;
  final String? selectedBuildingId;
  final int spentPoints;

  /// Spendable 綠幣: lifetime points minus what the shop took.
  int balance(int lifetimePoints) => lifetimePoints - spentPoints;

  static int landCount(int lifetimePoints) =>
      1 + lifetimePoints ~/ landEveryPoints;

  GardenState buy(ShopItem item, {required int lifetimePoints}) {
    if (ownedIds.contains(item.id)) {
      throw StateError('${item.id} already owned');
    }
    if (balance(lifetimePoints) < item.price) {
      throw StateError('Not enough points for ${item.id}');
    }
    return GardenState(
      ownedIds: {...ownedIds, item.id},
      selectedBuildingId: item.isBuilding ? item.id : selectedBuildingId,
      spentPoints: spentPoints + item.price,
    );
  }

  GardenState selectBuilding(String id) {
    if (!ownedIds.contains(id)) throw StateError('$id not owned');
    return GardenState(
        ownedIds: ownedIds, selectedBuildingId: id, spentPoints: spentPoints);
  }

  Map<String, dynamic> toJson() => {
        'ownedDecorationIds': ownedIds.toList()..sort(),
        'selectedBuildingId': selectedBuildingId,
        'spentPoints': spentPoints,
      };
}
