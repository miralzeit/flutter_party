import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../models/customer_review.dart';
import '../models/marketplace_vendor.dart';
import '../providers/reviews_provider.dart';
import '../providers/user_profile_provider.dart';

/// Lets a customer actually write a review — the missing half of the review
/// loop. On submit the review is stored (and surfaced to the moderation queue),
/// and the vendor's rating recomputes from real data.
class WriteReviewScreen extends ConsumerStatefulWidget {
  const WriteReviewScreen({super.key, required this.vendor});

  final MarketplaceVendor vendor;

  @override
  ConsumerState<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends ConsumerState<WriteReviewScreen> {
  int _rating = 0;
  final _bodyController = TextEditingController();
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: ref.read(userProfileProvider).fullName,
    );
  }

  @override
  void dispose() {
    _bodyController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  bool get _canSubmit => _rating > 0 && _nameController.text.trim().isNotEmpty;

  void _submit() {
    final name = _nameController.text.trim();
    if (_rating == 0 || name.isEmpty) return;

    final review = CustomerReview(
      id: 'r_${DateTime.now().microsecondsSinceEpoch}',
      vendorId: widget.vendor.id,
      vendorName: widget.vendor.name,
      reviewerName: name,
      rating: _rating,
      body: _bodyController.text.trim(),
      createdAt: DateTime.now(),
    );

    ref.read(reviewsProvider.notifier).addReview(review);
    Navigator.of(context).pop(true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Thanks! Your review has been posted.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.palette.eventPageBackground,
      appBar: AppBar(title: Text('Review ${widget.vendor.name}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          Text(
            'How was your experience?',
            style: AppTextStyles.headlineMd(color: context.palette.eventBlack)
                .copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
          ),
          const SizedBox(height: 16),
          _StarSelector(
            rating: _rating,
            onChanged: (value) => setState(() => _rating = value),
          ),
          const SizedBox(height: 28),
          Text(
            'Your name',
            style: AppTextStyles.labelMd(color: context.palette.eventBlack)
                .copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(hintText: 'Displayed with your review'),
          ),
          const SizedBox(height: 20),
          Text(
            'Your review',
            style: AppTextStyles.labelMd(color: context.palette.eventBlack)
                .copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _bodyController,
            minLines: 4,
            maxLines: 8,
            maxLength: 600,
            decoration: const InputDecoration(
              hintText: 'Share the details of your experience (optional)',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: context.palette.eventPrimary,
                foregroundColor: AppColors.onPrimary,
                disabledBackgroundColor: context.palette.eventMutedBackground,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
              ),
              onPressed: _canSubmit ? _submit : null,
              child: Text(
                'Post review',
                style: AppTextStyles.labelMd(color: AppColors.onPrimary)
                    .copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StarSelector extends StatelessWidget {
  const _StarSelector({required this.rating, required this.onChanged});

  final int rating;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var star = 1; star <= 5; star++)
          Semantics(
            button: true,
            label: '$star star${star == 1 ? '' : 's'}',
            selected: rating >= star,
            child: IconButton(
              onPressed: () => onChanged(star),
              iconSize: 40,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              constraints: const BoxConstraints(),
              icon: Icon(
                rating >= star ? Icons.star_rounded : Icons.star_outline_rounded,
                color: rating >= star
                    ? context.palette.ratingGold
                    : context.palette.eventMutedForeground,
              ),
            ),
          ),
      ],
    );
  }
}
