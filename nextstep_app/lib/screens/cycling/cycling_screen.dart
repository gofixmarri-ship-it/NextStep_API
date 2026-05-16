import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../providers/fitness_provider.dart';
import '../../widgets/app_shell.dart';

class CyclingScreen extends StatefulWidget {
  const CyclingScreen({super.key});

  @override
  State<CyclingScreen> createState() => _CyclingScreenState();
}

class _CyclingScreenState extends State<CyclingScreen> {
  @override
  void initState() {
    super.initState();
    final provider = context.read<FitnessProvider>();
    Future.microtask(provider.loadHistory);
  }

  @override
  Widget build(BuildContext context) {
    final fitness = context.watch<FitnessProvider>();
    final center = fitness.route.isNotEmpty ? fitness.route.last : const LatLng(28.6139, 77.2090);
    return AppShell(
      currentIndex: 2,
      child: Scaffold(
        appBar: AppBar(title: const Text('Cycling tracker')),
        body: Column(
          children: [
            Expanded(
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: center,
                  initialZoom: 15,
                  interactionOptions: const InteractionOptions(
                    flags: InteractiveFlag.drag | InteractiveFlag.pinchZoom | InteractiveFlag.doubleTapZoom,
                  ),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.nextstep.nextstep',
                  ),
                  if (fitness.route.length > 1)
                    PolylineLayer(
                      polylines: [
                        Polyline(
                          points: fitness.route,
                          strokeWidth: 5,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ],
                    ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: center,
                        width: 48,
                        height: 48,
                        child: Icon(
                          fitness.tracking ? Icons.navigation_rounded : Icons.location_pin,
                          color: Theme.of(context).colorScheme.tertiary,
                          size: 38,
                        ),
                      ),
                    ],
                  ),
                  RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution(
                        'OpenStreetMap contributors',
                        onTap: () {},
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: fitness.tracking ? fitness.stopRide : fitness.startRide,
                      icon: Icon(fitness.tracking ? Icons.stop_rounded : Icons.play_arrow_rounded),
                      label: Text(fitness.tracking ? 'Stop ride' : 'Start ride'),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 128,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: fitness.rides.take(8).map((ride) => SizedBox(
                  width: 220,
                  child: Card(
                    child: ListTile(
                      title: Text('${ride.distanceKm.toStringAsFixed(2)} km'),
                      subtitle: Text('${ride.averageSpeed.toStringAsFixed(1)} km/h avg'),
                      trailing: Text('${ride.calories} cal'),
                    ),
                  ),
                )).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
