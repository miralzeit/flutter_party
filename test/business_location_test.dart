import 'package:flutter_party/vendor/models/business.dart';
import 'package:flutter_test/flutter_test.dart';

Business _business({double? lat, double? lng}) => Business(
      name: 'Nissan Hall',
      category: businessCategories.first,
      latitude: lat,
      longitude: lng,
    );

void main() {
  group('Business map coordinates', () {
    test('a business without a pin has no coordinates', () {
      final business = _business();
      expect(business.latitude, isNull);
      expect(business.longitude, isNull);
      expect(business.hasCoordinates, isFalse);
    });

    test('both coordinates are required — half a pair is not a location', () {
      expect(_business(lat: 31.7156).hasCoordinates, isFalse);
      expect(_business(lng: 35.1872).hasCoordinates, isFalse);
    });

    test('a full pair counts as a pinned location', () {
      final business = _business(lat: 31.7156, lng: 35.1872);
      expect(business.hasCoordinates, isTrue);
      expect(business.latitude, 31.7156);
      expect(business.longitude, 35.1872);
    });

    test('coordinates survive a round trip through the field', () {
      final business = _business()
        ..latitude = 31.7054
        ..longitude = 35.2024;
      expect(business.hasCoordinates, isTrue);

      // Clearing the pin has to clear both halves, or hasCoordinates lies.
      business
        ..latitude = null
        ..longitude = null;
      expect(business.hasCoordinates, isFalse);
    });
  });
}
