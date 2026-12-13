import 'package:ecogarden/domain/carbon.dart';
import 'package:ecogarden/domain/models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _testFactors = EmissionFactors(
  kgPerKm: {
    TransportMode.scooter: 0.10,
    TransportMode.bus: 0.04,
    TransportMode.car: 0.20,
    TransportMode.walk: 0,
    TransportMode.youbike: 0,
  },
  source: 'test',
  version: 'test',
);

void main() {
  const calc = CarbonCalculator(_testFactors);

  test('bus instead of scooter for 3.4 km saves 0.20 kg', () {
    expect(
      calc.savedKg(
          baseline: TransportMode.scooter,
          actual: TransportMode.bus,
          km: 3.4),
      0.20,
    );
  });

  test('saving is never negative', () {
    expect(
      calc.savedKg(
          baseline: TransportMode.bus, actual: TransportMode.scooter, km: 2),
      0,
    );
  });

  test('trip kg is distance times factor', () {
    expect(calc.tripKg(TransportMode.car, 5), closeTo(1.0, 1e-9));
    expect(calc.tripKg(TransportMode.walk, 5), 0);
  });

  test('fromJson reads factors with source and version', () {
    final f = EmissionFactors.fromJson({
      'source': 'IOT',
      'version': '2026-12-13',
      'kgPerKm': {
        'scooter': 0.1,
        'bus': 0.04,
        'car': 0.2,
        'walk': 0,
        'youbike': 0,
      },
    });
    expect(f.source, 'IOT');
    expect(f.version, '2026-12-13');
    expect(f.kgPerKm[TransportMode.bus], 0.04);
  });

  test('fromJson rejects a missing mode', () {
    expect(
      () => EmissionFactors.fromJson({
        'source': 's',
        'version': 'v',
        'kgPerKm': {'bus': 0.04},
      }),
      throwsFormatException,
    );
  });

  test('load reads the bundled asset', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final f = await EmissionFactors.load(rootBundle);
    expect(f.source, isNotEmpty);
    expect(f.version, isNotEmpty);
    expect(f.kgPerKm.keys, containsAll(TransportMode.values));
  });
}
