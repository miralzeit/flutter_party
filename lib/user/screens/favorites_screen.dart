import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../models/marketplace_vendor.dart';
import '../providers/favorites_provider.dart';
import '../widgets/favorite_button.dart';
import 'vendor_detail_screen.dart';

/// The customer's saved (favorited) vendors.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoriteVendorsProvider);

    return Scaffold(
      backgroundColor: context.palette.eventPageBackground,
      appBar: AppBar(title: const Text('Favorites')),
      body: favorites.isEmpty
          ? _EmptyFavorites()
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                  itemCount: favorites.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) => _FavoriteTile(vendor: favorites[i]),
                ),
              ),
            ),
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile({required this.vendor});

  final MarketplaceVendor vendor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => VendorDetailScreen(vendor: vendor)),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.outlineVariant.withValues(alpha: 0.5)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            SizedBox(
              width: 96,
              height: 84,
              child: vendor.imageUrl.isEmpty
                  ? Container(
                      color: AppColors.surfaceContainerHigh,
                      child: const Icon(Icons.storefront_outlined, color: AppColors.outline),
                    )
                  : Image.network(
                      vendor.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: AppColors.surfaceContainerHigh,
                        child: const Icon(Icons.storefront_outlined, color: AppColors.outline),
                      ),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    vendor.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.labelMd(color: AppColors.onSurface).copyWith(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (vendor.category.isNotEmpty) ...[
                        Text(vendor.category, style: AppTextStyles.labelSm(color: AppColors.onSurfaceVariant)),
                        const SizedBox(width: 8),
                      ],
                      if (vendor.rating != null) ...[
                        Icon(Icons.star_rounded, size: 15, color: context.palette.eventAccent),
                        const SizedBox(width: 2),
                        Text(vendor.rating!.toStringAsFixed(1), style: AppTextStyles.labelSm(color: AppColors.onSurfaceVariant)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            FavoriteIconButton(vendor: vendor),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.favorite_border_rounded, size: 48, color: AppColors.outline),
            const SizedBox(height: 14),
            Text('No favorites yet', style: AppTextStyles.headlineMd(color: AppColors.onSurface)),
            const SizedBox(height: 8),
            Text(
              'Tap the heart on a vendor to save it here for quick access.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
