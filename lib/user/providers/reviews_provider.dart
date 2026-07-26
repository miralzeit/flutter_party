import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/customer_review.dart';

/// Shared storage key. The admin moderation queue reads the same key, so a
/// review a customer submits shows up in moderation (within the same device /
/// browser profile) — the loop the app previously left open.
const String reviewsPreferenceKey = 'eventflow.reviews';

/// Every review the customer has submitted, restored from local storage.
/// There is no reviews endpoint, so reviews written on this device are all the
/// app knows about.
final reviewsProvider =
    StateNotifierProvider<ReviewsNotifier, List<CustomerReview>>((ref) {
  return ReviewsNotifier()..load();
});

class ReviewsNotifier extends StateNotifier<List<CustomerReview>> {
  ReviewsNotifier() : super(const []);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(reviewsPreferenceKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      state = decoded
          .whereType<Map>()
          .map((m) => CustomerReview.fromJson(Map<String, dynamic>.from(m)))
          .toList();
    } catch (_) {
      // Corrupt store — keep the empty list rather than crash.
    }
  }

  Future<void> addReview(CustomerReview review) async {
    state = [review, ...state];
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      reviewsPreferenceKey,
      jsonEncode(state.map((r) => r.toJson()).toList()),
    );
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

