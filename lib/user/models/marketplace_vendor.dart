class MarketplaceVendor {
  const MarketplaceVendor({
    required this.id,
    required this.name,
    required this.description,
    required this.priceLevel,
    this.priceAmount,
    this.priceCurrency,
    required this.rating,
    required this.imageUrl,
    required this.phone,
    required this.whatsapp,
    this.category = '',
    this.location = '',
    this.latitude,
    this.longitude,
    this.capacity,
  });

  final String id;
  final String name;
  final String description;
  final String priceLevel;
  final double? priceAmount;
  final String? priceCurrency;
  final double? rating;
  final String imageUrl;
  final String phone;
  final String whatsapp;
  final String category;

  /// The vendor's city, used by the customer location filter.
  final String location;

  /// Map position, from the pin the vendor dropped when setting up their
  /// listing. Null when they never pinned one — such a vendor still appears in
  /// the list, it just can't be placed on the map.
  final double? latitude;
  final double? longitude;

  /// Whether this vendor can be shown on the map. Both halves are required —
  /// a lone latitude isn't a place.
  bool get hasCoordinates => latitude != null && longitude != null;

  /// Guest capacity, used by the customer capacity filter (venue-like
  /// categories). Null when the vendor didn't specify one.
  final int? capacity;

  factory MarketplaceVendor.fromJson(Map<String, dynamic> json) {
    return MarketplaceVendor(
      id: _stringValue(json, ['id', '_id', 'vendorId']),
      name: _stringValue(json, ['name', 'businessName', 'vendorName', 'title']),
      description: _stringValue(json, ['description', 'bio', 'summary']),
      category: _stringValue(json, ['category', 'categoryLabel', 'type']),
      priceLevel: _stringValue(json, ['priceLevel', 'priceRange', 'price']),
      priceAmount: _doubleValue(json, [
        'amount',
        'priceAmount',
        'priceValue',
        'convertedAmount',
      ]),
      priceCurrency: _stringValue(json, [
        'currency',
        'currencyCode',
        'priceCurrency',
        'convertedCurrency',
      ]),
      rating: _doubleValue(json, ['rating', 'averageRating', 'stars']),
      imageUrl: _stringValue(json, [
        'imageUrl',
        'photoUrl',
        'coverImage',
        'coverPhoto',
        'image',
        'photo',
      ]),
      phone: _stringValue(json, ['phone', 'phoneNumber', 'mobile']),
      whatsapp: _stringValue(json, ['whatsapp', 'whatsApp', 'whatsappNumber']),
      location: _stringValue(json, ['location', 'city', 'area']),
      latitude: _doubleValue(json, ['latitude', 'lat']),
      longitude: _doubleValue(json, ['longitude', 'lng', 'lon', 'long']),
      capacity: _intValue(json, ['capacity', 'guestCapacity', 'maxGuests']),
    );
  }

  MarketplaceVendor copyWith({
    String? id,
    String? name,
    String? description,
    String? priceLevel,
    double? priceAmount,
    String? priceCurrency,
    double? rating,
    String? imageUrl,
    String? phone,
    String? whatsapp,
    String? category,
    String? location,
    double? latitude,
    double? longitude,
    int? capacity,
  }) {
    return MarketplaceVendor(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      priceLevel: priceLevel ?? this.priceLevel,
      priceAmount: priceAmount ?? this.priceAmount,
      priceCurrency: priceCurrency ?? this.priceCurrency,
      rating: rating ?? this.rating,
      imageUrl: imageUrl ?? this.imageUrl,
      phone: phone ?? this.phone,
      whatsapp: whatsapp ?? this.whatsapp,
      category: category ?? this.category,
      location: location ?? this.location,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      capacity: capacity ?? this.capacity,
    );
  }
}

class PaginatedVendors {
  const PaginatedVendors({
    required this.vendors,
    required this.page,
    required this.limit,
    required this.hasNextPage,
  });

  final List<MarketplaceVendor> vendors;
  final int page;
  final int limit;
  final bool hasNextPage;

  factory PaginatedVendors.fromJson(Object? json) {
    if (json is List) {
      return PaginatedVendors(
        vendors: _vendorList(json),
        page: 1,
        limit: json.length,
        hasNextPage: false,
      );
    }

    if (json is! Map<String, dynamic>) {
      return const PaginatedVendors(
        vendors: [],
        page: 1,
        limit: 0,
        hasNextPage: false,
      );
    }

    final payload = _mapValue(json, ['data', 'result', 'payload']);
    final source = payload.isEmpty ? json : payload;
    final pagination = _mapValue(source, ['pagination', 'meta', 'pageInfo']);
    final items = _listValue(source, ['vendors', 'data', 'items', 'results']);
    final page =
        _intValue(pagination, ['page', 'currentPage']) ??
        _intValue(source, ['page', 'currentPage']) ??
        1;
    final limit =
        _intValue(pagination, ['limit', 'pageSize', 'perPage']) ??
        _intValue(source, ['limit', 'pageSize', 'perPage']) ??
        items.length;
    final totalPages =
        _intValue(pagination, ['totalPages', 'pages']) ??
        _intValue(source, ['totalPages', 'pages']);
    final explicitHasNext =
        _boolValue(pagination, ['hasNextPage', 'hasNext', 'nextPage']) ??
        _boolValue(source, ['hasNextPage', 'hasNext', 'nextPage']);

    return PaginatedVendors(
      vendors: _vendorList(items),
      page: page,
      limit: limit,
      hasNextPage:
          explicitHasNext ?? (totalPages == null ? false : page < totalPages),
    );
  }

  PaginatedVendors copyWithVendors(List<MarketplaceVendor> vendors) {
    return PaginatedVendors(
      vendors: vendors,
      page: page,
      limit: limit,
      hasNextPage: hasNextPage,
    );
  }
}

List<MarketplaceVendor> _vendorList(List<Object?> items) {
  return items
      .whereType<Map>()
      .map(
        (item) => MarketplaceVendor.fromJson(Map<String, dynamic>.from(item)),
      )
      .where((vendor) => vendor.name.isNotEmpty)
      .toList();
}

String _stringValue(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value == null) continue;
    final text = value.toString().trim();
    if (text.isNotEmpty) return text;
  }
  return '';
}

double? _doubleValue(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is num) return value.toDouble();
    if (value is String) {
      final parsed = double.tryParse(value);
      if (parsed != null) return parsed;
    }
  }
  return null;
}

int? _intValue(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null) return parsed;
    }
  }
  return null;
}

bool? _boolValue(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is bool) return value;
    if (value is num) return value > 0;
    if (value is String) {
      if (value.toLowerCase() == 'true') return true;
      if (value.toLowerCase() == 'false') return false;
    }
  }
  return null;
}

Map<String, dynamic> _mapValue(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is Map) return Map<String, dynamic>.from(value);
  }
  return const {};
}

List<Object?> _listValue(Map<String, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value is List) return value;
  }
  return const [];
}
