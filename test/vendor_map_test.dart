import 'package:flutter_party/user/models/marketplace_vendor.dart';
import 'package:flutter_party/user/providers/vendor_filter_provider.dart';
import 'package:flutter_test/flutter_test.dart';

MarketplaceVendor _vendor({
  String id = 'v1',
  String location = 'Bethlehem',
  double? lat,
  double? lng,
}) =>
    MarketplaceVendor(
      id: id,
      name: 'Nissan Hall',
      description: '',
      priceLevel: '',
      rating: 4.6,
      imageUrl: '',
      phone: '',
      whatsapp: '',
      location: location,
      latitude: lat,
      longitude: lng,
    );

void main() {
  group('MarketplaceVendor map coordinates', () {
    test('a vendor without a pin cannot be mapped', () {
      expect(_vendor().hasCoordinates, isFalse);
    });

    test('both halves are required', () {
      expect(_vendor(lat: 31.7156).hasCoordinates, isFalse);
      expect(_vendor(lng: 35.1872).hasCoordinates, isFalse);
    });

    test('a full pair can be mapped', () {
      expect(_vendor(lat: 31.7156, lng: 35.1872).hasCoordinates, isTrue);
    });
  });

  group('MarketplaceVendor.fromJson', () {
    test('reads the canonical latitude/longitude keys', () {
      final vendor = MarketplaceVendor.fromJson(const {
        'id': 'v1',
        'name': 'Nissan Hall',
        'latitude': 31.7156,
        'longitude': 35.1872,
      });
      expect(vendor.latitude, 31.7156);
      expect(vendor.longitude, 35.1872);
      expect(vendor.hasCoordinates, isTrue);
    });

    test('accepts the common short aliases a backend might send', () {
      final vendor = MarketplaceVendor.fromJson(const {
        'id': 'v1',
        'name': 'Nissan Hall',
        'lat': 31.70,
        'lng': 35.20,
      });
      expect(vendor.latitude, 31.70);
      expect(vendor.longitude, 35.20);
    });

    test('a payload with no coordinates simply is not mappable', () {
      final vendor = MarketplaceVendor.fromJson(const {'id': 'v1', 'name': 'Nissan Hall'});
      expect(vendor.hasCoordinates, isFalse);
    });
  });

  group('MarketplaceVendor.copyWith', () {
    // The vendor API runs every result through copyWith to absolutise image
    // URLs; if that dropped coordinates, every pin would vanish before the map
    // ever saw it.
    test('preserves coordinates when copying unrelated fields', () {
      final copy = _vendor(lat: 31.7156, lng: 35.1872)
          .copyWith(imageUrl: 'https://example.com/a.png');
      expect(copy.latitude, 31.7156);
      expect(copy.longitude, 35.1872);
    });

    test('can set coordinates on a vendor that had none', () {
      expect(_vendor().copyWith(latitude: 31.70, longitude: 35.20).hasCoordinates, isTrue);
    });
  });

  group('the map shows the same slice as the list', () {
    final vendors = [
      _vendor(id: 'a', location: 'Bethlehem', lat: 31.70, lng: 35.20),
      _vendor(id: 'b', location: 'Ramallah', lat: 31.90, lng: 35.20),
      _vendor(id: 'c', location: 'Hebron', lat: 31.53, lng: 35.09),
      // In a selected city but never pinned — listed, not mappable.
      _vendor(id: 'd', location: 'Bethlehem'),
    ];

    test('selected cities narrow what the map receives', () {
      final visible = applyVendorFilters(
        vendors,
        const VendorFilters(locations: {'Bethlehem', 'Ramallah'}),
      );
      expect(visible.map((v) => v.id), containsAll(['a', 'b', 'd']));
      expect(visible.map((v) => v.id), isNot(contains('c')));
    });

    test('the pin count counts only vendors that can be placed', () {
      final visible = applyVendorFilters(
        vendors,
        const VendorFilters(locations: {'Bethlehem'}),
      );
      // Two Bethlehem vendors are listed, but only one has a pin.
      expect(visible, hasLength(2));
      expect(visible.where((v) => v.hasCoordinates), hasLength(1));
    });
  });
}
