import 'package:flutter/material.dart';
import '../services/quality_score_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// Headline "Business Quality Score" card: score/100, star tier, a "more
/// complete than N% of vendors" line, and a progress bar.
class QualityScoreHeaderCard extends StatelessWidget {
  const QualityScoreHeaderCard({super.key, required this.result});

  final QualityScoreResult result;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final percentage = result.percentage;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF296678), const Color(0xFF17505F)],
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: [
          BoxShadow(color: cs.primary.withValues(alpha: .22), blurRadius: 24, offset: const Offset(0, 12)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text('Business Quality Score', style: AppTextStyles.labelMd(color: Colors.white)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$percentage', style: AppTextStyles.displayLg(color: Colors.white)),
              Text(' / 100', style: AppTextStyles.headlineMd(color: Colors.white.withValues(alpha: .7))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (var i = 0; i < 5; i++)
                Icon(i < result.starCount ? Icons.star : Icons.star_border, color: AppColors.ratingGold, size: 16),
              const SizedBox(width: 8),
              Text(result.tierLabel, style: AppTextStyles.labelMd(color: Colors.white)),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'More complete than ${result.percentileBeatsVendors}% of vendors.',
            style: AppTextStyles.bodyMd(color: Colors.white.withValues(alpha: .85)),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: LinearProgressIndicator(
              value: percentage / 100,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: .2),
              valueColor: const AlwaysStoppedAnimation(AppColors.ratingGold),
            ),
          ),
        ],
      ),
    );
  }
}

/// The profile-completeness checklist. Only missing items are shown by
/// default — each explains why it matters and how many points completing it
/// is worth — with a collapsed "N completed" row that expands to reveal the
/// rest, so the list stays short and focused on what to actually do next.
class QualityChecklist extends StatelessWidget {
  const QualityChecklist({super.key, required this.result, required this.onComplete});

  final QualityScoreResult result;
  final ValueChanged<ChecklistItem> onComplete;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final missing = result.missing;
    final done = result.done;

    if (missing.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cs.tertiaryContainer.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            Icon(Icons.check_circle, color: cs.tertiary, size: 18),
            const SizedBox(width: 10),
            Expanded(child: Text('Your profile is fully complete!', style: AppTextStyles.labelMd(color: AppColors.tertiaryText))),
          ],
        ),
      );
    }

    return Column(
      children: [
        for (final item in missing) _missingRow(context, item),
        if (done.isNotEmpty) _completedSummary(context, done),
      ],
    );
  }

  Widget _missingRow(BuildContext context, ChecklistItem item) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: InkWell(
        onTap: () => onComplete(item),
        // A leading gold accent bar sized to the row height (a left-only
        // Border can't coexist with a borderRadius, so it's a strip instead).
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 3, color: AppColors.ratingGold),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(child: Text(item.label, style: AppTextStyles.labelMd())),
                                Text('+${item.points}', style: AppTextStyles.labelSm(color: AppColors.tertiaryText)),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(item.whyItMatters, style: AppTextStyles.labelSm()),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right, size: 18, color: cs.outline),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _completedSummary(BuildContext context, List<ChecklistItem> done) {
    final cs = Theme.of(context).colorScheme;
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 4),
        iconColor: cs.tertiary,
        collapsedIconColor: cs.tertiary,
        title: Row(
          children: [
            Icon(Icons.check_circle, color: cs.tertiary, size: 16),
            const SizedBox(width: 8),
            Text('${done.length} completed', style: AppTextStyles.labelMd(color: AppColors.tertiaryText)),
          ],
        ),
        children: [
          for (final item in done)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.check, size: 16, color: cs.tertiary),
                  const SizedBox(width: 8),
                  Text(item.label, style: AppTextStyles.bodyMd(color: cs.onSurface)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
