import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

/// The steps of Penny's scripted day, in order (SPEC §2).
enum StepId {
  onboarding,
  routePlan,
  busStop,
  busRide,
  walkToClass,
  lunchContainer,
  drinkTumbler,
  eveningGarden,
  summary,
}

class ScenarioStep {
  const ScenarioStep({
    required this.id,
    required this.timeLabel,
    required this.place,
    required this.title,
    required this.description,
    this.samplePhotos = const [],
  });

  factory ScenarioStep.fromJson(Map<String, dynamic> json) => ScenarioStep(
        id: StepId.values.byName(json['id'] as String),
        timeLabel: json['timeLabel'] as String,
        place: json['place'] as String,
        title: json['title'] as String,
        description: json['description'] as String,
        samplePhotos: [
          for (final p in (json['samplePhotos'] as List? ?? const []))
            p as String,
        ],
      );

  final StepId id;

  /// Start time of the step as `HH:MM`; fed to `DemoClock.jumpTo`.
  final String timeLabel;
  final String place;
  final String title;
  final String description;

  /// File names under `assets/photos/` offered by the Demo Control Panel.
  final List<String> samplePhotos;
}

class Scenario {
  const Scenario(this.steps);

  static const assetPath = 'assets/data/scenario_day.json';

  final List<ScenarioStep> steps;

  ScenarioStep step(StepId id) => steps.firstWhere((s) => s.id == id);

  static Future<Scenario> load(AssetBundle bundle) async {
    final raw = await bundle.loadString(assetPath);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return Scenario([
      for (final s in json['steps'] as List)
        ScenarioStep.fromJson(s as Map<String, dynamic>),
    ]);
  }
}
