import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/business.dart';
import '../screens/location_picker_screen.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import '../utils/price_format.dart';
import 'package_card_customer_view.dart';
import 'service_card_customer_view.dart';
import 'status_pill.dart';

/// Read-only, "how customers see me" rendering of an entire [Business] —
/// header (name/category/status/location), the business blurb, key facts
/// (hours, capacity, price, contacts), features, services, packages and
/// FAQs, all in one scroll. Standalone and stateless so it can back both the
/// Dashboard "Preview" screen and the onboarding Review step from a single
/// source of truth.
///
/// Empty sections simply don't render — a bare-bones draft shows only what it
/// actually has, never empty scaffolding.
class BusinessListingView extends StatelessWidget {
  const BusinessListingView({
    super.key,
    required this.business,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 24),
    this.header,
    this.footer,
  });

  final Business business;
  final EdgeInsetsGeometry padding;

  /// Optional widget rendered as the first scrolling item (e.g. a hero photo),
  /// so it scrolls away with the content instead of being pinned above it.
  final Widget? header;

  /// Optional widget rendered as the last scrolling item (e.g. the customer
  /// reviews section on the marketplace detail screen), so it scrolls with the
  /// listing instead of needing a second scroll view.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final services = business.services;
    final packages = business.packages;
    final features = business.features;
    final faqs = business.faqs;

    return ListView(
      padding: padding,
      children: [
        if (header != null) ...[
          header!,
          const SizedBox(height: 20),
        ],
        _Header(business: business),
        if (business.description.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(business.description, style: AppTextStyles.bodyLg()),
        ],
        const SizedBox(height: 20),
        _KeyFacts(business: business),
        if (business.hasCoordinates) ...[
          const SizedBox(height: 28),
          _SectionTitle('Location'),
          const SizedBox(height: 12),
          _LocationMap(business: business),
        ],
        if (features.isNotEmpty) ...[
          const SizedBox(height: 28),
          _SectionTitle('Features & Amenities'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final feature in features) _FeatureChip(label: feature)],
          ),
        ],
        const SizedBox(height: 28),
        _SectionTitle('Services', count: services.length),
        const SizedBox(height: 12),
        if (services.isEmpty)
          _EmptyLine('No services listed yet.')
        else
          for (final service in services) ...[
            ServiceCardCustomerView(service: service),
            const SizedBox(height: 12),
          ],
        const SizedBox(height: 16),
        _SectionTitle('Packages', count: packages.length),
        const SizedBox(height: 12),
        if (packages.isEmpty)
          _EmptyLine('No packages listed yet.')
        else
          for (final package in packages) ...[
            PackageCardCustomerView(package: package),
            const SizedBox(height: 12),
          ],
        if (faqs.isNotEmpty) ...[
          const SizedBox(height: 28),
          _SectionTitle('FAQs'),
          const SizedBox(height: 12),
          for (final faq in faqs) ...[
            _FaqTile(faq: faq),
            const SizedBox(height: 8),
          ],
        ],
        if (footer != null) ...[
          const SizedBox(height: 8),
          footer!,
        ],
      ],
    );
  }
}

/// Name, category icon, live status pill and city.
class _Header extends StatelessWidget {
  const _Header({required this.business});

  final Business business;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: cs.primaryContainer.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(businessCategoryIcon(business.category), color: cs.primary, size: 28),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(business.name.isEmpty ? 'Your Business' : business.name, style: AppTextStyles.headlineMd()),
              const SizedBox(height: 4),
              Text(business.category, style: AppTextStyles.bodyMd(color: cs.onSurfaceVariant)),
              const SizedBox(height: 8),
              Row(
                children: [
                  StatusPill(status: business.status),
                  if (business.location.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.place_outlined, size: 14, color: cs.onSurfaceVariant),
                          const SizedBox(width: 2),
                          Flexible(
                            child: Text(
                              business.location,
                              style: AppTextStyles.labelSm(color: cs.onSurfaceVariant),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Compact grid of the at-a-glance facts a customer scans first: starting
/// price, hours, capacity and contact channels. Each row only appears when
/// the business actually has that value.
class _KeyFacts extends ConsumerWidget {
  const _KeyFacts({required this.business});

  final Business business;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = <(IconData, String)>[
      if (business.basePrice != null)
        (Icons.attach_money_rounded, 'Starting from ${formatVendorPrice(business.basePrice!, ref, context)}'),
      if (business.businessHours.isNotEmpty) (Icons.schedule_outlined, business.businessHours),
      if (business.capacity != null) (Icons.groups_outlined, 'Up to ${business.capacity} guests'),
      if (business.address.isNotEmpty) (Icons.location_on_outlined, business.address),
      if (business.whatsapp.isNotEmpty) (Icons.chat_outlined, 'WhatsApp: ${business.whatsapp}'),
      if (business.instagram.isNotEmpty) (Icons.camera_alt_outlined, business.instagram),
      if (business.facebook.isNotEmpty) (Icons.facebook_outlined, business.facebook),
    ];

    if (rows.isEmpty) return const SizedBox.shrink();

    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(rows[i].$1, size: 18, color: cs.primary),
                const SizedBox(width: 12),
                Expanded(child: Text(rows[i].$2, style: AppTextStyles.bodyMd(color: cs.onSurface))),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The business's pinned position, with a button out to a full map app for
/// directions — the listing shows *where*, the OS handles *how to get there*.
class _LocationMap extends StatelessWidget {
  const _LocationMap({required this.business});

  final Business business;

  Future<void> _openDirections(BuildContext context) async {
    final uri = Uri.parse(
      'https://www.openstreetmap.org/?mlat=${business.latitude}'
      '&mlon=${business.longitude}#map=17/${business.latitude}/${business.longitude}',
    );
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the map.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LocationPreviewMap(
          point: LatLng(business.latitude!, business.longitude!),
          height: 180,
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => _openDirections(context),
          icon: const Icon(Icons.directions_outlined, size: 18),
          label: const Text('Open in Maps'),
          style: OutlinedButton.styleFrom(
            foregroundColor: cs.primary,
            side: BorderSide(color: cs.outlineVariant),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.count});

  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        Text(title, style: AppTextStyles.headlineMd()),
        if (count != null) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Text('$count', style: AppTextStyles.labelSm(color: cs.onSurfaceVariant)),
          ),
        ],
      ],
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cs.tertiaryContainer.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: cs.tertiary.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check, size: 14, color: cs.tertiary),
          const SizedBox(width: 6),
          Text(label, style: AppTextStyles.labelSm(color: cs.tertiary)),
        ],
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.faq});

  final Faq faq;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(faq.question, style: AppTextStyles.labelMd()),
          const SizedBox(height: 6),
          Text(faq.answer, style: AppTextStyles.bodyMd(color: cs.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _EmptyLine extends StatelessWidget {
  const _EmptyLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppTextStyles.bodyMd(color: Theme.of(context).colorScheme.onSurfaceVariant));
}
