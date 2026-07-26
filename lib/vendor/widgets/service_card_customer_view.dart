import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/business.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import '../utils/price_format.dart';

/// Read-only, customer-facing rendering of a single [Service]. Standalone so
/// it can be reused both as a vendor-side preview and inside a future
/// customer browsing flow.
class ServiceCardCustomerView extends ConsumerWidget {
  const ServiceCardCustomerView({super.key, required this.service, this.onCta, this.ctaLabel = 'Contact'});

  final Service service;
  final VoidCallback? onCta;
  final String ctaLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            height: 180,
            color: cs.primaryContainer.withValues(alpha: 0.12),
            child: Icon(Icons.room_service_outlined, color: cs.primary, size: 48),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (service.category.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(AppRadius.dflt),
                    ),
                    child: Text(service.category, style: AppTextStyles.labelSm(color: cs.primary)),
                  ),
                const SizedBox(height: 8),
                Text(service.name, style: AppTextStyles.headlineMd()),
                const SizedBox(height: 4),
                Text(
                  service.price != null ? formatVendorPrice(service.price!, ref, context) : 'Price on request',
                  style: AppTextStyles.labelMd(color: cs.primary),
                ),
                if (service.description.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(service.description, style: AppTextStyles.bodyMd()),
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
