import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/customer_review.dart';

/// Shared storage key. The admin moderation queue reads the same key, so a
/// review a customer submits shows up in moderation (within the same device /
/// browser profile) — the loop the app previously left open.
const String reviewsPreferenceKey = 'eventflow.reviews';

/// All reviews the app knows about: demo seeds (so ratings look real out of the
/// box) plus every review the customer has submitted (persisted).
final reviewsProvider =
    StateNotifierProvider<ReviewsNotifier, List<CustomerReview>>((ref) {
  return ReviewsNotifier()..load();
});

class ReviewsNotifier extends StateNotifier<List<CustomerReview>> {
  ReviewsNotifier() : super(_seedReviews);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(reviewsPreferenceKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      final submitted = decoded
          .whereType<Map>()
          .map((m) => CustomerReview.fromJson(Map<String, dynamic>.from(m)))
          .toList();
      state = [...submitted, ..._seedReviews];
    } catch (_) {
      // Corrupt store — fall back to seeds rather than crash.
    }
  }

  Future<void> addReview(CustomerReview review) async {
    state = [review, ...state];
    final prefs = await SharedPreferences.getInstance();
    final submitted =
        state.where((r) => !r.seeded).map((r) => r.toJson()).toList();
    await prefs.setString(reviewsPreferenceKey, jsonEncode(submitted));
  }
}

/// A vendor's reviews, newest first.
List<CustomerReview> reviewsForVendor(
  List<CustomerReview> all,
  String vendorId,
) {
  final list = all.where((r) => r.vendorId == vendorId).toList()
    ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return list;
}

/// A vendor's rating rolled up from its reviews. When a vendor has no reviews
/// yet, callers fall back to the catalog's seed rating.
VendorRatingSummary ratingSummaryForVendor(
  List<CustomerReview> all,
  String vendorId,
) {
  final list = all.where((r) => r.vendorId == vendorId).toList();
  if (list.isEmpty) return const VendorRatingSummary(average: 0, count: 0);
  final total = list.fold<int>(0, (sum, r) => sum + r.rating);
  return VendorRatingSummary(
    average: total / list.length,
    count: list.length,
  );
}

final List<CustomerReview> _seedReviews = [
  CustomerReview(
    id: 'seed_grandhall_1',
    vendorId: 'grandhall',
    vendorName: 'The Grand Hall',
    reviewerName: 'Layla A.',
    rating: 5,
    body:
        'Stunning venue and the staff handled every detail. Our guests are still talking about the garden.',
    createdAt: DateTime(2024, 6, 2),
    verified: true,
    seeded: true,
  ),
  CustomerReview(
    id: 'seed_grandhall_2',
    vendorId: 'grandhall',
    vendorName: 'The Grand Hall',
    reviewerName: 'Omar K.',
    rating: 5,
    body: 'Spacious, elegant and great value for the size. Parking was easy for all our guests.',
    createdAt: DateTime(2024, 5, 18),
    verified: true,
    seeded: true,
  ),
  CustomerReview(
    id: 'seed_grandhall_3',
    vendorId: 'grandhall',
    vendorName: 'The Grand Hall',
    reviewerName: 'Nadia S.',
    rating: 4,
    body: 'Beautiful hall. Only note is the music had to stop a little early.',
    createdAt: DateTime(2024, 4, 27),
    seeded: true,
  ),
  CustomerReview(
    id: 'seed_goldenfork_1',
    vendorId: 'goldenfork',
    vendorName: 'Golden Fork Catering',
    reviewerName: 'Rami H.',
    rating: 5,
    body: 'The live grill station was a hit and the vegan options were genuinely great.',
    createdAt: DateTime(2024, 6, 10),
    verified: true,
    seeded: true,
  ),
  CustomerReview(
    id: 'seed_goldenfork_2',
    vendorId: 'goldenfork',
    vendorName: 'Golden Fork Catering',
    reviewerName: 'Dana M.',
    rating: 4,
    body: 'Delicious food and professional waitstaff. Portions were generous.',
    createdAt: DateTime(2024, 5, 30),
    seeded: true,
  ),
  CustomerReview(
    id: 'seed_lumen_1',
    vendorId: 'lumen',
    vendorName: 'Lumen Photography',
    reviewerName: 'Sara T.',
    rating: 5,
    body: 'The teaser arrived in 48 hours exactly as promised and the full album is breathtaking.',
    createdAt: DateTime(2024, 6, 15),
    verified: true,
    seeded: true,
  ),
];
