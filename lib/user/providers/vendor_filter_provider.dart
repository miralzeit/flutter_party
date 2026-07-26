import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/marketplace_vendor.dart';
import 'currency_provider.dart';

/// How the vendor list is ordered.
enum VendorSort { recommended, ratingHigh, priceLow, priceHigh }

extension VendorSortLabel on VendorSort {
  String get label => switch (this) {
        VendorSort.recommended => 'Recommended',
        VendorSort.ratingHigh => 'Top rated',
        VendorSort.priceLow => 'Price: low to high',
        VendorSort.priceHigh => 'Price: high to low',
      };
}

/// The customer's active marketplace filters. All the data these filter on
/// (price, capacity, city, category, rating) already lives on every listing —
/// this is what finally makes it searchable, e.g. "a hall in Bethlehem for
/// 300 guests under 5000".
class VendorFilters {
  const VendorFilters({
    this.category,
    this.location,
    this.minPrice,
    this.maxPrice,
    this.minCapacity,
    this.minRating,
    this.sort = VendorSort.recommended,
  });

  final String? category;
  final String? location;
  final double? minPrice;
  final double? maxPrice;
  final int? minCapacity;
  final double? minRating;
  final VendorSort sort;

  static const VendorFilters none = VendorFilters();

  /// How many refinement filters are set (category lives on the browse rail and
  /// is counted separately, so it's excluded here).
  int get activeCount {
    var count = 0;
    if (location != null) count++;
    if (minPrice != null || maxPrice != null) count++;
    if (minCapacity != null) count++;
    if (minRating != null) count++;
    if (sort != VendorSort.recommended) count++;
    return count;
  }

  bool get hasAny => activeCount > 0 || category != null;

  VendorFilters copyWith({
    Object? category = _unset,
    Object? location = _unset,
    Object? minPrice = _unset,
    Object? maxPrice = _unset,
    Object? minCapacity = _unset,
    Object? minRating = _unset,
    VendorSort? sort,
  }) {
    return VendorFilters(
      category: category == _unset ? this.category : category as String?,
      location: location == _unset ? this.location : location as String?,
      minPrice: minPrice == _unset ? this.minPrice : minPrice as double?,
      maxPrice: maxPrice == _unset ? this.maxPrice : maxPrice as double?,
      minCapacity:
          minCapacity == _unset ? this.minCapacity : minCapacity as int?,
      minRating: minRating == _unset ? this.minRating : minRating as double?,
      sort: sort ?? this.sort,
    );
  }

  /// Clears everything except the category (so "clear filters" on the sheet
  /// keeps the category chip the customer tapped on the rail).
  VendorFilters clearedKeepingCategory() => VendorFilters(category: category);
}

const Object _unset = Object();

/// Applies [filters] to [vendors]: category, city, price range, capacity and
/// minimum rating narrow the set; [VendorFilters.sort] orders it.
List<MarketplaceVendor> applyVendorFilters(
  List<MarketplaceVendor> vendors,
  VendorFilters filters,
) {
  final result = vendors.where((vendor) {
    if (filters.category != null && vendor.category != filters.category) {
      return false;
    }
    if (filters.location != null &&
        vendor.location.toLowerCase() != filters.location!.toLowerCase()) {
      return false;
    }
    final price = vendor.priceAmount;
    if (filters.minPrice != null && (price == null || price < filters.minPrice!)) {
      return false;
    }
    if (filters.maxPrice != null && (price == null || price > filters.maxPrice!)) {
      return false;
    }
    if (filters.minCapacity != null &&
        (vendor.capacity == null || vendor.capacity! < filters.minCapacity!)) {
      return false;
    }
    if (filters.minRating != null &&
        (vendor.rating == null || vendor.rating! < filters.minRating!)) {
      return false;
    }
    return true;
  }).toList();

  int byPrice(MarketplaceVendor a, MarketplaceVendor b, {required bool ascending}) {
    final pa = a.priceAmount ?? (ascending ? double.infinity : double.negativeInfinity);
    final pb = b.priceAmount ?? (ascending ? double.infinity : double.negativeInfinity);
    return ascending ? pa.compareTo(pb) : pb.compareTo(pa);
  }

  switch (filters.sort) {
    case VendorSort.recommended:
      break;
    case VendorSort.ratingHigh:
      result.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
    case VendorSort.priceLow:
      result.sort((a, b) => byPrice(a, b, ascending: true));
    case VendorSort.priceHigh:
      result.sort((a, b) => byPrice(a, b, ascending: false));
  }
  return result;
}

/// The single source of truth for the customer's marketplace filters, read by
/// the vendor list and the filter sheet. Category is included here so the
/// browse rail and the filter sheet never disagree.
///
/// The price bounds are held in whatever currency was selected when they were
/// set, so switching currency drops them — a "under 3,000" set in shekels
/// would silently mean "under $3,000" otherwise, and hide almost nothing.
final vendorFiltersProvider = StateProvider<VendorFilters>((ref) {
  ref.listen<String>(currencyProvider, (previous, next) {
    if (previous == null || previous == next) return;
    final filters = ref.controller.state;
    if (filters.minPrice == null && filters.maxPrice == null) return;
    ref.controller.state = filters.copyWith(minPrice: null, maxPrice: null);
  });
  return VendorFilters.none;
});
