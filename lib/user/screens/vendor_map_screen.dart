import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../theme/app_palette.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../../vendor/screens/location_picker_screen.dart' show kDefaultMapCenter;
import '../../vendor/screens/map_attribution.dart';
import '../models/marketplace_vendor.dart';
import '../widgets/favorite_button.dart';
import '../widgets/vendor_photo.dart';
import 'vendor_detail_screen.dart';

/// See the vendors on a map. Tapping a pin raises that vendor's card, and
/// tapping the card opens the full listing.
///
/// Takes the vendors the browse list is already showing, so the selected
/// cities, category and filters all carry over — this is the same result set
/// seen a different way, not a second search.
class VendorMapScreen extends ConsumerStatefulWidget {
  const VendorMapScreen({super.key, required this.vendors, this.subtitle});

  final List<MarketplaceVendor> vendors;

  /// What's being shown, e.g. "Bethlehem, Ramallah" — so the map says which
  /// slice of the marketplace these pins are.
  final String? subtitle;

  @override
  ConsumerState<VendorMapScreen> createState() => _VendorMapScreenState();
}

class _VendorMapScreenState extends ConsumerState<VendorMapScreen> {
  final _mapController = MapController();

  /// Only vendors with a pin can be drawn; the rest are reported in the banner
  /// so a customer isn't left wondering why the map shows fewer than the list.
  late final List<MarketplaceVendor> _mappable =
      widget.vendors.where((v) => v.hasCoordinates).toList();

  MarketplaceVendor? _selected;

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  LatLng _pointOf(MarketplaceVendor vendor) =>
      LatLng(vendor.latitude!, vendor.longitude!);

  void _selectVendor(MarketplaceVendor vendor) {
    setState(() => _selected = vendor);
    _mapController.move(_pointOf(vendor), _mapController.camera.zoom);
  }

  void _openVendor(MarketplaceVendor vendor) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => VendorDetailScreen(vendor: vendor)),
    );
  }

  /// A camera that shows every pin at once, or the default city view when
  /// there's nothing to show.
  ({LatLng center, double zoom}) get _initialCamera {
    if (_mappable.isEmpty) return (center: kDefaultMapCenter, zoom: 12);
    if (_mappable.length == 1) return (center: _pointOf(_mappable.single), zoom: 15);

    var minLat = _mappable.first.latitude!;
    var maxLat = minLat;
    var minLng = _mappable.first.longitude!;
    var maxLng = minLng;
    for (final vendor in _mappable) {
      minLat = vendor.latitude! < minLat ? vendor.latitude! : minLat;
      maxLat = vendor.latitude! > maxLat ? vendor.latitude! : maxLat;
      minLng = vendor.longitude! < minLng ? vendor.longitude! : minLng;
      maxLng = vendor.longitude! > maxLng ? vendor.longitude! : maxLng;
    }
    final latSpan = (maxLat - minLat).abs();
    final lngSpan = (maxLng - minLng).abs();
    return (
      center: LatLng((minLat + maxLat) / 2, (minLng + maxLng) / 2),
      zoom: _zoomForSpan(latSpan > lngSpan ? latSpan : lngSpan),
    );
  }

  /// Rough fit from how far apart the pins are: a wider spread needs a lower
  /// zoom. Browsing several cities at once lands in the 8–10 range.
  double _zoomForSpan(double degrees) {
    if (degrees <= 0.01) return 14;
    if (degrees <= 0.05) return 12;
    if (degrees <= 0.2) return 10;
    if (degrees <= 1) return 8;
    return 6;
  }

  @override
  Widget build(BuildContext context) {
    final camera = _initialCamera;
    final unmapped = widget.vendors.length - _mappable.length;
    final selected = _selected;
    final subtitle = widget.subtitle;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vendors on the map'),
        bottom: subtitle == null
            ? null
            : PreferredSize(
                preferredSize: const Size.fromHeight(26),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelSm(
                        color: context.palette.eventMutedForeground,
                      ),
                    ),
                  ),
                ),
              ),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: camera.center,
              initialZoom: camera.zoom,
              // Tapping empty map dismisses the card, the same way tapping off
              // a sheet closes it.
              onTap: (_, _) => setState(() => _selected = null),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.partyapp.app',
              ),
              MarkerLayer(
                markers: [
                  for (final vendor in _mappable)
                    Marker(
                      point: _pointOf(vendor),
                      width: 46,
                      height: 46,
                      // Bottom-tip on the coordinate, not the icon's middle.
                      alignment: Alignment.topCenter,
                      child: _VendorPin(
                        selected: vendor.id == selected?.id,
                        onTap: () => _selectVendor(vendor),
                      ),
                    ),
                ],
              ),
              const MapAttribution(),
            ],
          ),
          if (_mappable.isEmpty)
            _Banner(
              icon: Icons.location_off_outlined,
              message: widget.vendors.isEmpty
                  ? 'No vendors to show here yet.'
                  : "None of these vendors have pinned a location yet, so "
                        "there's nothing to place on the map.",
            )
          else if (unmapped > 0)
            _Banner(
              icon: Icons.info_outline,
              message: '$unmapped of ${widget.vendors.length} vendors '
                  "haven't pinned a location and aren't shown here.",
            ),
          if (selected != null)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: SafeArea(
                top: false,
                child: _VendorMapCard(
                  vendor: selected,
                  onOpen: () => _openVendor(selected),
                  onDismiss: () => setState(() => _selected = null),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A map pin. The selected one grows and switches to the filled icon so it
/// stays findable once its card covers part of the map.
class _VendorPin extends StatelessWidget {
  const _VendorPin({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Icon(
        selected ? Icons.location_on : Icons.location_on_outlined,
        size: selected ? 46 : 38,
        color: context.palette.eventPrimary,
        shadows: const [
          Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
    );
  }
}

/// The card raised by tapping a pin: enough to recognise the vendor, with a
/// tap-through to the full listing.
class _VendorMapCard extends StatelessWidget {
  const _VendorMapCard({
    required this.vendor,
    required this.onOpen,
    required this.onDismiss,
  });

  final MarketplaceVendor vendor;
  final VoidCallback onOpen;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.palette.eventBackground,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      elevation: 6,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.md),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: VendorPhoto(
                    seed: vendor.id,
                    imageUrl: vendor.imageUrl,
                    category: vendor.category,
                    iconSize: 24,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      vendor.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelMd(color: context.palette.eventBlack)
                          .copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      vendor.location.isEmpty ? vendor.category : vendor.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.labelSm(
                        color: context.palette.eventMutedForeground,
                      ),
                    ),
                    if (vendor.rating != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        '★ ${vendor.rating!.toStringAsFixed(1)}',
                        style: AppTextStyles.labelSm(color: context.palette.eventPrimary),
                      ),
                    ],
                  ],
                ),
              ),
              FavoriteIconButton(vendor: vendor),
              IconButton(
                tooltip: 'Dismiss',
                icon: const Icon(Icons.close_rounded, size: 20),
                color: context.palette.eventMutedForeground,
                onPressed: onDismiss,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A message floated over the map when some or all vendors can't be placed.
class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 12,
      right: 12,
      top: 12,
      child: Material(
        color: context.palette.eventBackground,
        borderRadius: BorderRadius.circular(AppRadius.md),
        elevation: 3,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 18, color: context.palette.eventPrimary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: AppTextStyles.labelSm(color: context.palette.eventBlack),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
