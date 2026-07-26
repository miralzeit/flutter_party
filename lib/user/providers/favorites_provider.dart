import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/marketplace_vendor.dart';

/// The customer's favorited vendors, an ordered in-memory list so the
/// Favorites screen can render them and cards can reflect their state.
/// Not persisted — favorites reset when the app restarts.
final favoriteVendorsProvider =
    StateNotifierProvider<FavoriteVendorsNotifier, List<MarketplaceVendor>>(
  (ref) => FavoriteVendorsNotifier(),
);

class FavoriteVendorsNotifier extends StateNotifier<List<MarketplaceVendor>> {
  FavoriteVendorsNotifier() : super(const []);

  bool isFavorite(String id) => state.any((v) => v.id == id);

  void toggle(MarketplaceVendor vendor) {
    if (isFavorite(vendor.id)) {
      state = state.where((v) => v.id != vendor.id).toList();
    } else {
      state = [...state, vendor];
    }
  }
}
