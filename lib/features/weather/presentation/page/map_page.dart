import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../common/providers.dart';
import '../../../../core/l10n/app_localizations.dart';

class MapPage extends ConsumerWidget {
  const MapPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coordsAsync = ref.watch(coordinatesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.translate('map'))),
      body: coordsAsync.when(
        data: (coord) {
          if (coord == null) {
            return Center(child: Text(context.locationNotFound));
          }
          return FlutterMap(
            options: MapOptions(
              initialCenter: coord,
              initialZoom: 12,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'clima_app',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: coord,
                    width: 40,
                    height: 40,
                    child: Icon(Icons.location_pin, color: Colors.red, size: 40),
                  ),
                ],
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(context.locationNotFound)),
      ),
    );
  }
}
