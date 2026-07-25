/// A review a customer wrote about a vendor. This is the piece the app was
/// missing: the admin moderation queue and the vendor "report a review" screen
/// both existed, but customers had no way to actually write one, so every
/// rating on screen was a hardcoded seed. A [CustomerReview] gives a rating
/// real provenance.
class CustomerReview {
  CustomerReview({
    required this.id,
    required this.vendorId,
    required this.vendorName,
    required this.reviewerName,
    required this.rating,
    required this.body,
    required this.createdAt,
    this.verified = false,
    this.seeded = false,
  });

  final String id;
  final String vendorId;
  final String vendorName;
  final String reviewerName;

  /// 1–5 stars.
  final int rating;
  final String body;
  final DateTime createdAt;

  /// Whether the reviewer is a platform-verified guest (a trust badge).
  final bool verified;

  /// True for demo seed reviews; false for reviews a customer actually
  /// submitted (only these get persisted and pushed to moderation).
  final bool seeded;

  Map<String, dynamic> toJson() => {
        'id': id,
        'vendorId': vendorId,
        'vendorName': vendorName,
        'reviewerName': reviewerName,
        'rating': rating,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'verified': verified,
      };

  factory CustomerReview.fromJson(Map<String, dynamic> json) {
    return CustomerReview(
      id: (json['id'] ?? '').toString(),
      vendorId: (json['vendorId'] ?? '').toString(),
      vendorName: (json['vendorName'] ?? '').toString(),
      reviewerName: (json['reviewerName'] ?? '').toString(),
      rating: (json['rating'] is num) ? (json['rating'] as num).toInt() : 0,
      body: (json['body'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      verified: json['verified'] == true,
    );
  }
}

/// A vendor's rating rolled up from its reviews — what makes the number on the
/// card defensible instead of decorative.
class VendorRatingSummary {
  const VendorRatingSummary({required this.average, required this.count});

  final double average;
  final int count;

  bool get hasReviews => count > 0;
}
