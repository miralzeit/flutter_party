import 'package:flutter_party/shared/service_areas.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('browsableCities', () {
    test('offers the configured cities before anything has loaded', () {
      final cities = browsableCities(const []);
      for (final city in kServiceAreaCities) {
        expect(cities, contains(city));
      }
    });

    test('the cities from the example are all offered', () {
      final cities = browsableCities(const []);
      expect(cities, containsAll(['Bethlehem', 'Beit Jala', 'Ramallah']));
    });

    test('adds cities seen on real listings', () {
      final cities = browsableCities(const ['Gaza']);
      expect(cities, contains('Gaza'));
      expect(cities, contains('Bethlehem'));
    });

    test('de-duplicates case- and whitespace-insensitively', () {
      final cities = browsableCities(const ['  bethlehem ', 'BETHLEHEM']);
      final matches = cities.where((c) => c.toLowerCase() == 'bethlehem');
      expect(matches, hasLength(1));
      // The configured spelling wins over whatever casing a listing used.
      expect(matches.single, 'Bethlehem');
    });

    test('ignores blank city values', () {
      expect(browsableCities(const ['', '   ']).length, kServiceAreaCities.length);
    });

    test('is sorted and stable regardless of input order', () {
      final first = browsableCities(const ['Gaza', 'Zababdeh']);
      final second = browsableCities(const ['Zababdeh', 'Gaza']);
      expect(first, second);
      final sorted = [...first]
        ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
      expect(first, sorted);
    });
  });
}
