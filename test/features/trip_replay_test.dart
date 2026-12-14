import 'dart:convert';

import 'package:ecogarden/domain/models.dart';
import 'package:ecogarden/features/bus_trip/trip_replay.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('replay emits frames in time order and the run reaches 3', () async {
    final user = [
      for (final p in jsonDecode(
              await rootBundle.loadString('assets/data/gps_bus_trip.json'))
          as List)
        GeoPoint.fromJson(p as Map<String, dynamic>),
    ];
    final buses = await loadBusTracks(rootBundle);
    expect(buses.keys, containsAll(['DEMO-25-01', 'DEMO-35-02']));

    final frames =
        await TripReplay(user, buses).play(tick: Duration.zero).toList();
    expect(frames, hasLength(user.length));
    for (var i = 1; i < frames.length; i++) {
      expect(frames[i].user.t.isAfter(frames[i - 1].user.t), isTrue);
    }
    final firstThree = frames.indexWhere((f) => f.matchedRun >= 3);
    expect(firstThree, greaterThanOrEqualTo(0));
    expect(firstThree, lessThan(frames.length - 1));
    expect(frames.last.buses.keys, containsAll(['DEMO-25-01', 'DEMO-35-02']));
  });
}
