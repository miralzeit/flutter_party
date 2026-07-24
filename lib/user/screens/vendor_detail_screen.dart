import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../../vendor/widgets/business_listing_view.dart';
import '../models/marketplace_vendor.dart';
import '../services/marketplace_catalog.dart';
import '../widgets/favorite_button.dart';

/// Customer-facing vendor detail. The body reuses the vendor app's
/// [BusinessListingView] — the exact "how customers see you" listing a vendor
/// builds in the vendor panel — so browse and the vendor's own preview are one
/// and the same. A hero photo tops it and a sticky Call/WhatsApp bar anchors it.
class VendorDetailScreen extends StatelessWidget {
  const VendorDetailScreen({super.key, required this.vendor});

  final MarketplaceVendor vendor;

  Future<void> _launch(BuildContext context, Uri uri, String failure) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure)));
    }
  }

  void _call(BuildContext context) {
    final phone = vendor.phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (phone.isEmpty) return;
    _launch(context, Uri(scheme: 'tel', path: phone), 'Could not start a call.');
  }

  void _whatsApp(BuildContext context) {
    final number = vendor.whatsapp.replaceAll(RegExp(r'[^0-9]'), '');
    if (number.isEmpty) return;
    _launch(context, Uri.parse('https://wa.me/$number'), 'Could not open WhatsApp.');
  }

  @override
  Widget build(BuildContext context) {
    final business = marketplaceBusinessById(vendor.id);

    final hero = vendor.imageUrl.isEmpty
        ? null
        : ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                vendor.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  color: AppColors.surfaceContainerHigh,
                  child: const Icon(Icons.storefront_outlined, size: 48, color: AppColors.outline),
                ),
              ),
            ),
          );

    return Scaffold(
      appBar: AppBar(
        title: Text(vendor.name),
        actions: [FavoriteIconButton(vendor: vendor)],
      ),
      body: business == null
          ? Center(child: Text('Details are unavailable.', style: AppTextStyles.bodyMd()))
          // The hero photo is passed as the listing's scrolling header, so it
          // moves up with the content instead of staying fixed.
          : BusinessListingView(business: business, header: hero),
      bottomNavigationBar: _ContactBar(
        onCall: vendor.phone.isEmpty ? null : () => _call(context),
        onWhatsApp: vendor.whatsapp.isEmpty ? null : () => _whatsApp(context),
      ),
    );
  }
}

class _ContactBar extends StatelessWidget {
  const _ContactBar({required this.onCall, required this.onWhatsApp});

  final VoidCallback? onCall;
  final VoidCallback? onWhatsApp;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: const BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          border: Border(top: BorderSide(color: AppColors.outlineVariant)),
        ),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: onCall,
                icon: const Icon(Icons.phone_rounded, size: 19),
                label: const Text('Call'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onWhatsApp,
                icon: const Icon(Icons.chat_rounded, size: 19),
                label: const Text('WhatsApp'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
