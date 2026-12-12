import 'package:ecogarden/domain/models.dart';
import 'package:ecogarden/scenario/demo_clock.dart';
import 'package:ecogarden/scenario/scenario.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Scenario.load', () {
    late Scenario scenario;

    setUpAll(() async {
      scenario = await Scenario.load(rootBundle);
    });

    test('has the 9 steps in StepId order', () {
      expect(scenario.steps.map((s) => s.id), StepId.values);
    });

    test('starts with onboarding at 07:50 and ends with summary at 21:00', () {
      expect(scenario.steps.first.id, StepId.onboarding);
      expect(scenario.steps.first.timeLabel, '07:50');
      expect(scenario.steps.last.id, StepId.summary);
      expect(scenario.steps.last.timeLabel, '21:00');
    });

    test('photo steps list the sample photos from the plan', () {
      List<String> photos(StepId id) => scenario.step(id).samplePhotos;
      expect(photos(StepId.busStop), ['stop_sign_dorm.jpg', 'stop_sign_fcu.jpg']);
      expect(photos(StepId.lunchContainer),
          ['container_reusable.jpg', 'container_disposable.jpg']);
      expect(photos(StepId.drinkTumbler),
          ['tumbler.jpg', 'container_reusable.jpg']);
      expect(photos(StepId.busRide), isEmpty);
    });

    test('every sample photo is a bundled asset', () async {
      for (final step in scenario.steps) {
        for (final photo in step.samplePhotos) {
          final data = await rootBundle.load('assets/photos/$photo');
          expect(data.lengthInBytes, greaterThan(0), reason: photo);
        }
      }
    });

    test('time labels are HH:MM and never go backwards', () {
      final times = scenario.steps.map((s) => s.timeLabel).toList();
      for (final t in times) {
        expect(RegExp(r'^\d\d:\d\d$').hasMatch(t), isTrue, reason: t);
      }
      final sorted = [...times]..sort();
      expect(times, sorted);
    });
  });

  group('DemoClock', () {
    test('jumpTo sets the time on Thursday 2026-12-17', () {
      final clock = DemoClock()..jumpTo('08:20');
      expect(clock.now, DateTime(2026, 12, 17, 8, 20));
      expect(clock.now.weekday, DateTime.thursday);
    });

    test('starts at 07:50 on the demo day', () {
      expect(DemoClock().now, DateTime(2026, 12, 17, 7, 50));
    });

    test('rejects malformed times', () {
      expect(() => DemoClock().jumpTo('8:2'), throwsFormatException);
      expect(() => DemoClock().jumpTo('25:00'), throwsFormatException);
    });
  });

  test('GeoPoint parses fixture JSON', () {
    final p = GeoPoint.fromJson(
        {'lat': 24.1789, 'lng': 120.6474, 't': '2026-12-17T08:20:00+08:00'});
    expect(p.lat, 24.1789);
    expect(p.t.toUtc(), DateTime.utc(2026, 12, 17, 0, 20));
  });
}
