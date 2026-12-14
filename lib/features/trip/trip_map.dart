import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/models.dart';
import '../../theme/tokens.dart';
import '../bus_trip/trip_replay.dart';

/// OSM map with the student's trail and dot, plus bus dots.
class TripMap extends ConsumerWidget {
  const TripMap({
    super.key,
    required this.trail,
    required this.center,
    this.buses = const {},
    this.highlightBus,
  });

  final List<GeoPoint> trail;
  final GeoPoint center;
  final Map<String, GeoPoint> buses;

  /// The bus being matched (dark green); others are grey distractors.
  final String? highlightBus;

  static LatLng _ll(GeoPoint p) => LatLng(p.lat, p.lng);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tiles = ref.watch(mapTilesEnabledProvider);
    final me = trail.isEmpty ? center : trail.last;
    return ClipRRect(
      borderRadius: BorderRadius.circular(EcoRadii.card + 4),
      child: ColoredBox(
        color: EcoColors.primarySoft,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: _ll(center),
            initialZoom: 15,
            interactionOptions:
                const InteractionOptions(flags: InteractiveFlag.none),
          ),
          children: [
            if (tiles)
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'tw.edu.fcu.ecogarden.demo',
              ),
            if (trail.length > 1)
              PolylineLayer(polylines: [
                Polyline(
                    points: [for (final p in trail) _ll(p)],
                    color: EcoColors.primary,
                    strokeWidth: 4),
              ]),
            MarkerLayer(markers: [
              for (final e in buses.entries)
                Marker(
                  point: _ll(e.value),
                  width: 30,
                  height: 30,
                  child: _Dot(
                    key: ValueKey('bus-${e.key}'),
                    color: e.key == highlightBus
                        ? EcoColors.primaryDark
                        : Colors.grey,
                    icon: Icons.directions_bus,
                  ),
                ),
              Marker(
                point: _ll(me),
                width: 22,
                height: 22,
                child: _Dot(
                    key: const ValueKey('user-dot'), color: EcoColors.primary),
              ),
            ]),
            if (tiles)
              SimpleAttributionLayer.singleLink(
                  text: '© OpenStreetMap contributors',
                  backgroundColor: Colors.white70),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({super.key, required this.color, this.icon});

  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
        ),
        child: icon == null
            ? null
            : Icon(icon, size: 14, color: Colors.white),
      );
}
