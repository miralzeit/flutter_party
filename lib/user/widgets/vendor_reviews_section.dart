import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../models/customer_review.dart';
import '../models/marketplace_vendor.dart';
import '../providers/reviews_provider.dart';
import '../screens/write_review_screen.dart';

/// The reviews block on the vendor detail screen: the rolled-up rating (with
/// real provenance), a "Write a review" button, and the reviews themselves.
class VendorReviewsSection extends ConsumerWidget {
  const VendorReviewsSection({super.key, required this.vendor});

  final MarketplaceVendor vendor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(reviewsProvider);
    final reviews = reviewsForVendor(all, vendor.id);
    final summary = ratingSummaryForVendor(all, vendor.id);
    // Fall back to the catalog's seed rating only until the vendor has reviews.
    final displayRating =
        summary.hasReviews ? summary.average : (vendor.rating ?? 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 40),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                'Reviews',
                style: AppTextStyles.headlineMd(color: context.palette.eventBlack)
                    .copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
              ),
            ),
            Icon(Icons.star_rounded, size: 20, color: AppColors.ratingGold),
            const SizedBox(width: 4),
            Text(
              displayRating.toStringAsFixed(1),
              style: AppTextStyles.labelMd(color: context.palette.eventBlack)
                  .copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
            ),
            const SizedBox(width: 6),
            Text(
              summary.hasReviews
                  ? '(${summary.count})'
                  : '(no reviews yet)',
              style: AppTextStyles.labelSm(color: context.palette.eventMutedForeground),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => WriteReviewScreen(vendor: vendor),
              ),
            ),
            icon: const Icon(Icons.rate_review_outlined, size: 19),
            label: const Text('Write a review'),
            style: OutlinedButton.styleFrom(
              foregroundColor: context.palette.eventPrimary,
              side: BorderSide(color: context.palette.eventPrimary, width: 1.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (reviews.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Be the first to review ${vendor.name}.',
              style: AppTextStyles.bodyMd(color: context.palette.eventMutedForeground),
            ),
          )
        else
          for (final review in reviews) ...[
            _ReviewTile(review: review),
            const SizedBox(height: 12),
          ],
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final CustomerReview review;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.palette.eventMutedBackground,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        review.reviewerName,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelMd(color: context.palette.eventBlack)
                            .copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
                      ),
                    ),
                    if (review.verified) ...[
                      const SizedBox(width: 6),
                      Icon(Icons.verified_rounded,
                          size: 15, color: context.palette.eventPrimary),
                    ],
                  ],
                ),
              ),
              Semantics(
                label: '${review.rating} out of 5 stars',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var star = 1; star <= 5; star++)
                      Icon(
                        star <= review.rating
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 15,
                        color: star <= review.rating
                            ? AppColors.ratingGold
                            : context.palette.eventMutedForeground,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            DateFormat.yMMMd().format(review.createdAt),
            style: AppTextStyles.labelSm(color: context.palette.eventMutedForeground),
          ),
          if (review.body.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              review.body,
              style: AppTextStyles.bodyMd(color: context.palette.eventBlack),
            ),
          ],
        ],
      ),
    );
  }
}
