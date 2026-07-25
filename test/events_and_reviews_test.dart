import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_party/user/models/customer_review.dart';
import 'package:flutter_party/user/providers/event_provider.dart';
import 'package:flutter_party/user/providers/reviews_provider.dart';

void main() {
  group('EventsNotifier multi-event', () {
    test('adds and removes events', () {
      final notifier = EventsNotifier();
      final before = notifier.state.length;
      notifier.addEvent(ActiveEvent(
        eventType: 'Graduation',
        eventName: 'Grad Party',
        eventDate: DateTime(2026, 6, 1),
        location: 'Ramallah',
      ));
      expect(notifier.state.length, before + 1);
      final id = notifier.state.last.id;
      notifier.removeEvent(id);
      expect(notifier.state.length, before);
    });
  });

  group('Review rollups', () {
    final reviews = [
      CustomerReview(
        id: '1', vendorId: 'v1', vendorName: 'V1', reviewerName: 'A',
        rating: 5, body: '', createdAt: DateTime(2024, 1, 1),
      ),
      CustomerReview(
        id: '2', vendorId: 'v1', vendorName: 'V1', reviewerName: 'B',
        rating: 3, body: '', createdAt: DateTime(2024, 2, 1),
      ),
      CustomerReview(
        id: '3', vendorId: 'v2', vendorName: 'V2', reviewerName: 'C',
        rating: 4, body: '', createdAt: DateTime(2024, 1, 1),
      ),
    ];

    test('rating summary averages a vendor\'s reviews', () {
      final summary = ratingSummaryForVendor(reviews, 'v1');
      expect(summary.count, 2);
      expect(summary.average, 4.0);
      expect(summary.hasReviews, isTrue);
    });

    test('a vendor with no reviews reports no provenance', () {
      final summary = ratingSummaryForVendor(reviews, 'unknown');
      expect(summary.hasReviews, isFalse);
      expect(summary.count, 0);
    });

    test('reviews are returned newest first', () {
      final list = reviewsForVendor(reviews, 'v1');
      expect(list.first.id, '2'); // Feb before Jan
    });

    test('a review round-trips through JSON', () {
      final json = reviews.first.toJson();
      final restored = CustomerReview.fromJson(json);
      expect(restored.rating, 5);
      expect(restored.vendorId, 'v1');
    });
  });
}
