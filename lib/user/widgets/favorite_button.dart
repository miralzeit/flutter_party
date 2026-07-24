import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/app_palette.dart';
import '../models/marketplace_vendor.dart';
import '../providers/favorites_provider.dart';

const _heartColor = Color(0xFFDB1A1A);

/// Circular heart toggle overlaid on a vendor photo (marketplace cards).
class FavoriteOverlayButton extends ConsumerWidget {
  const FavoriteOverlayButton({super.key, required this.vendor});

  final MarketplaceVendor vendor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFav = ref.watch(favoriteVendorsProvider).any((v) => v.id == vendor.id);
    return Material(
      color: Colors.white.withValues(alpha: 0.92),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => ref.read(favoriteVendorsProvider.notifier).toggle(vendor),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(
            isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            color: isFav ? _heartColor : context.palette.eventDarkIcon,
            size: 22,
            semanticLabel: isFav ? 'Remove from favorites' : 'Add to favorites',
          ),
        ),
      ),
    );
  }
}

/// Plain heart [IconButton] for app bars.
class FavoriteIconButton extends ConsumerWidget {
  const FavoriteIconButton({super.key, required this.vendor});

  final MarketplaceVendor vendor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFav = ref.watch(favoriteVendorsProvider).any((v) => v.id == vendor.id);
    return IconButton(
      tooltip: isFav ? 'Remove from favorites' : 'Add to favorites',
      icon: Icon(
        isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: isFav ? _heartColor : null,
      ),
      onPressed: () => ref.read(favoriteVendorsProvider.notifier).toggle(vendor),
    );
  }
}
