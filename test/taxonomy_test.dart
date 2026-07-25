import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_party/shared/event_categories.dart';
import 'package:flutter_party/vendor/models/business.dart';
import 'package:flutter_party/vendor/services/quality_score_service.dart';

void main() {
  group('Unified taxonomy', () {
    test('vendor registration categories come from the shared taxonomy', () {
      expect(businessCategories, equals(kEventCategoryLabels));
    });

    test('venue-like set is derived from the taxonomy, not hardcoded', () {
      expect(kVenueLikeCategories, contains('Halls'));
      expect(kVenueLikeCategories, contains('Catering'));
      expect(kVenueLikeCategories, contains('Decor'));
      // Old divergent labels must NOT be present anymore.
      expect(kVenueLikeCategories, isNot(contains('Wedding Hall')));
      expect(kVenueLikeCategories, isNot(contains('Decoration')));
    });

    test('every category resolves to an icon', () {
      for (final category in kEventCategories) {
        expect(eventCategoryIcon(category.label), isNotNull);
      }
    });
  });

  group('Quality score capacity/parking gating', () {
    test('a "Halls" business is scored on capacity & parking', () {
      final hall = Business(
        name: 'Test Hall',
        category: 'Halls',
        capacity: 300,
        features: const ['Free Parking'],
      );
      final result = computeQualityScore(hall);
      final labels = result.items.map((i) => i.label).toList();
      // Venue-like categories expose capacity + parking checklist items.
      expect(labels.any((l) => l.toLowerCase().contains('capacity')), isTrue);
      expect(labels.any((l) => l.toLowerCase().contains('parking')), isTrue);
    });

    test('a "Photography" business is NOT penalized for capacity/parking', () {
      final photographer = Business(name: 'Test Photo', category: 'Photography');
      final result = computeQualityScore(photographer);
      final labels = result.items.map((i) => i.label.toLowerCase()).toList();
      expect(labels.any((l) => l.contains('capacity')), isFalse);
      expect(labels.any((l) => l.contains('parking')), isFalse);
    });

    test('percentage is normalized per category (empty -> 100)', () {
      final empty = QualityScoreResult(items: const []);
      expect(empty.percentage, 100);
    });
  });
}
