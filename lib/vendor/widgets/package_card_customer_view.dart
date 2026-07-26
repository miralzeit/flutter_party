import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/business.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import '../utils/price_format.dart';

/// Read-only, customer-facing rendering of a single [Package]. Standalone so
/// it can be reused both as a vendor-side preview and inside a future
/// customer browsing flow.
class PackageCardCustomerView extends ConsumerWidget {
  const PackageCardCustomerView({super.key, required this.package, this.onCta, this.ctaLabel = 'Contact'});

  final Package package;
  final VoidCallback? onCta;
  final String ctaLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final savings = package.savings;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: cs.primary, width: 1.5),
        boxShadow: [BoxShadow(color: cs.primary.withValues(alpha: 0.12), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 180,
                color: cs.primaryContainer.withValues(alpha: 0.12),
                child: Icon(Icons.card_giftcard_outlined, color: cs.primary, size: 48),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                  child: Text('BUNDLE & SAVE', style: AppTextStyles.labelSm(color: cs.onPrimary)),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(package.name, style: AppTextStyles.headlineMd()),
                const SizedBox(height: 6),
                if (package.price == null)
                  Text('Price on request', style: AppTextStyles.labelMd(color: cs.primary))
                else if (savings != null) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        formatVendorPrice(package.originalPrice, ref, context),
                        style: AppTextStyles.bodyMd(color: cs.outline).copyWith(decoration: TextDecoration.lineThrough),
                      ),
                      const SizedBox(width: 8),
                      Text(formatVendorPrice(package.price!, ref, context), style: AppTextStyles.headlineMd(color: cs.primary)),
                    ],
                  ),
                ] else
                  Text(formatVendorPrice(package.price!, ref, context), style: AppTextStyles.labelMd(color: cs.primary)),
                if (package.description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(package.description, style: AppTextStyles.bodyMd()),
                ],
                if (package.includedServices.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text('Includes', style: AppTextStyles.labelMd()),
                  const SizedBox(height: 8),
                  for (final service in package.includedServices)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, color: cs.tertiary, size: 18),
                          const SizedBox(width: 8),
                          Expanded(child: Text(service.name, style: AppTextStyles.bodyMd(color: cs.onSurface))),
                        ],
                      ),
                    ),
                ],
                if (savings != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: cs.tertiaryContainer.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.dflt),
                      border: Border.all(color: cs.tertiary.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.savings_outlined, size: 16, color: cs.tertiary),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'You Save ${formatVendorPrice(savings, ref, context)}',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.labelMd(color: cs.tertiary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: onCta,
                    style: ElevatedButton.styleFrom(backgroundColor: cs.primary),
                    child: Text(ctaLabel),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
