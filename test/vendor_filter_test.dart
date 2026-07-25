import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_party/user/models/marketplace_vendor.dart';
import 'package:flutter_party/user/providers/vendor_filter_provider.dart';

MarketplaceVendor _vendor({
  required String id,
  String category = 'Halls',
  String location = 'Bethlehem',
  double? price,
  int? capacity,
  double? rating,
}) {
  return MarketplaceVendor(
    id: id,
    name: id,
    description: '',
    priceLevel: '',
    priceAmount: price,
    priceCurrency: 'ILS',
    rating: rating,
    imageUrl: '',
    phone: '',
    whatsapp: '',
    category: category,
    location: location,
    capacity: capacity,
  );
}

void main() {
  final vendors = [
    _vendor(id: 'a', category: 'Halls', location: 'Bethlehem', price: 5000, capacity: 500, rating: 4.9),
    _vendor(id: 'b', category: 'Halls', location: 'Beit Jala', price: 3200, capacity: 220, rating: 4.7),
    _vendor(id: 'c', category: 'Catering', location: 'Bethlehem', price: 90, capacity: null, rating: 4.8),
    _vendor(id: 'd', category: 'Photography', location: 'Bethlehem', price: 1500, capacity: null, rating: 4.5),
  ];

  test('category filter narrows to a single category', () {
    final result = applyVendorFilters(vendors, const VendorFilters(category: 'Halls'));
    expect(result.map((v) => v.id), containsAll(['a', 'b']));
    expect(result.map((v) => v.id), isNot(contains('c')));
  });

  test('location filter is case-insensitive', () {
    final result = applyVendorFilters(vendors, const VendorFilters(location: 'beit jala'));
    expect(result.map((v) => v.id), equals(['b']));
  });

  test('price range filters on the vendor price', () {
    final result = applyVendorFilters(
      vendors,
      const VendorFilters(minPrice: 1000, maxPrice: 6000),
    );
    expect(result.map((v) => v.id), containsAll(['a', 'b', 'd']));
    expect(result.map((v) => v.id), isNot(contains('c')));
  });

  test('capacity filter excludes vendors below the minimum (and unknown capacity)', () {
    final result = applyVendorFilters(vendors, const VendorFilters(minCapacity: 300));
    expect(result.map((v) => v.id), equals(['a']));
  });

  test('minimum rating filter', () {
    final result = applyVendorFilters(vendors, const VendorFilters(minRating: 4.8));
    expect(result.map((v) => v.id), containsAll(['a', 'c']));
    expect(result.map((v) => v.id), isNot(contains('d')));
  });

  test('sort by price ascending', () {
    final result = applyVendorFilters(vendors, const VendorFilters(sort: VendorSort.priceLow));
    expect(result.first.id, 'c'); // 90 is cheapest
    expect(result.last.id, 'a'); // 5000 is priciest
  });

  test('sort by rating puts the highest first', () {
    final result = applyVendorFilters(vendors, const VendorFilters(sort: VendorSort.ratingHigh));
    expect(result.first.id, 'a'); // 4.9
  });

  test('activeCount ignores category but counts refinements', () {
    const filters = VendorFilters(category: 'Halls', location: 'Bethlehem', minRating: 4.5);
    expect(filters.activeCount, 2); // location + rating, not category
    expect(filters.hasAny, isTrue);
  });

  test('copyWith can clear a field to null', () {
    const filters = VendorFilters(minCapacity: 300);
    final cleared = filters.copyWith(minCapacity: null);
    expect(cleared.minCapacity, isNull);
  });
}
