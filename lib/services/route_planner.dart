import '../domain/models.dart';

/// One way to get to class, with numbers computed in code (never by AI).
class RouteOption {
  const RouteOption({
    required this.mode,
    required this.minutes,
    required this.departAt,
    required this.arriveAt,
    required this.late,
    required this.tripKg,
    required this.savedKg,
    required this.points,
    this.busNext,
    this.bikesAvailable,
    this.docksFree,
  });

  final TransportMode mode;
  final int minutes;
  final DateTime departAt;
  final DateTime arriveAt;
  final bool late;
  final double tripKg;
  final double savedKg;
  final int points;

  /// `HH:MM` of the bus to take, bus only.
  final String? busNext;
  final int? bikesAvailable;
  final int? docksFree;
}
