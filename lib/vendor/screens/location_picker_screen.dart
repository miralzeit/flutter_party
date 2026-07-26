import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import 'map_attribution.dart';

/// Bethlehem — where the marketplace is centred. Used as the opening view when
/// a vendor hasn't pinned anything yet, so the map starts somewhere recognisable
/// instead of in the middle of the ocean at 0,0.
const LatLng kDefaultMapCenter = LatLng(31.7054, 35.2024);

/// Screen — "Select on Map". A vendor taps (or drags) to drop a pin on their
/// business, and the chosen [LatLng] is popped back to the caller. Returns null
/// if they back out without confirming.
///
/// Tiles come from OpenStreetMap directly, so there's no API key and no account
/// — just the usage policy, which is why [MapAttribution] is always visible and
/// the tile layer identifies the app by package name.
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key, this.initial});

  /// The vendor's existing pin, so reopening the picker starts where they left
  /// off rather than resetting to the city centre.
  final LatLng? initial;

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  late LatLng? _selected = widget.initial;

  void _select(LatLng point) => setState(() => _selected = point);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final selected = _selected;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select on Map'),
        actions: [
          if (selected != null)
            TextButton(
              onPressed: () => Navigator.of(context).pop(selected),
              child: const Text('Save'),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(
              selected == null
                  ? 'Tap the map to drop a pin on your business.'
                  : 'Tap again to move the pin, then Save.',
              style: AppTextStyles.bodyMd(color: cs.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: selected ?? kDefaultMapCenter,
                initialZoom: 14,
                onTap: (_, point) => _select(point),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.partyapp.app',
                ),
                if (selected != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: selected,
                        width: 44,
                        height: 44,
                        // Bottom-centred so the pin's tip sits on the exact
                        // coordinate rather than the icon's middle.
                        alignment: Alignment.topCenter,
                        child: Icon(Icons.location_on, size: 44, color: cs.primary),
                      ),
                    ],
                  ),
                const MapAttribution(),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    selected == null
                        ? 'No location selected'
                        : 'Latitude: ${selected.latitude.toStringAsFixed(4)}   '
                              'Longitude: ${selected.longitude.toStringAsFixed(4)}',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.labelMd(color: cs.onSurface),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: selected == null
                        ? null
                        : () => Navigator.of(context).pop(selected),
                    style: ElevatedButton.styleFrom(backgroundColor: cs.primary),
                    child: const Text('Save this location'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small read-only map showing one pinned location — the vendor form's
/// preview of what they picked, and the customer listing's "where is this".
class LocationPreviewMap extends StatelessWidget {
  const LocationPreviewMap({
    super.key,
    required this.point,
    this.height = 160,
    this.zoom = 15,
  });

  final LatLng point;
  final double height;
  final double zoom;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: SizedBox(
        height: height,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: point,
            initialZoom: zoom,
            // A preview is a picture, not a map to explore — gestures here
            // would fight the scrolling list it sits inside.
            interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.partyapp.app',
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: point,
                  width: 40,
                  height: 40,
                  alignment: Alignment.topCenter,
                  child: Icon(Icons.location_on, size: 40, color: cs.primary),
                ),
              ],
            ),
            const MapAttribution(),
          ],
        ),
      ),
    );
  }
}
