import 'package:ecogarden/domain/garden.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ShopCatalog catalog;
  setUpAll(() async => catalog = await ShopCatalog.load());

  test('catalog has the 15 iOS items at iOS price / 10', () {
    expect(catalog.items, hasLength(15));
    expect(catalog.byId('fern').price, 12);
    expect(catalog.byId('fern').name, '蕨類小叢');
    expect(catalog.byId('treehouse').price, 140);
    expect(catalog.byId('cabin').isBuilding, isTrue);
    expect(catalog.byId('sakura').isBuilding, isFalse);
  });

  test('buying fern with 90 lifetime points leaves 78', () {
    final g = GardenState.starter.buy(catalog.byId('fern'), lifetimePoints: 90);
    expect(g.ownedIds, contains('fern'));
    expect(g.balance(90), 78);
  });

  test('buying twice or beyond the balance throws', () {
    final g = GardenState.starter.buy(catalog.byId('fern'), lifetimePoints: 90);
    expect(() => g.buy(catalog.byId('fern'), lifetimePoints: 90),
        throwsStateError);
    expect(
        () => GardenState.starter
            .buy(catalog.byId('treehouse'), lifetimePoints: 90),
        throwsStateError);
  });

  test('buying a building selects it; selecting needs ownership', () {
    final g = GardenState.starter.buy(catalog.byId('cabin'), lifetimePoints: 200);
    expect(g.selectedBuildingId, 'cabin');
    expect(() => g.selectBuilding('pavilion'), throwsStateError);
  });

  test('land grows every 100 lifetime points', () {
    expect(GardenState.landCount(0), 1);
    expect(GardenState.landCount(250), 3);
  });

  test('JSON uses the shared Firestore field names', () {
    final g = GardenState.starter.buy(catalog.byId('cabin'), lifetimePoints: 200);
    final json = g.toJson();
    expect(json['ownedDecorationIds'], ['cabin']);
    expect(json['selectedBuildingId'], 'cabin');
    expect(json['spentPoints'], 80);
    final back = GardenState.fromJson(json);
    expect(back.ownedIds, {'cabin'});
    expect(back.spentPoints, 80);
  });
}
