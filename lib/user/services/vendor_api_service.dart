import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/marketplace_vendor.dart';
import 'marketplace_catalog.dart';

const String defaultApiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://localhost:3000',
);

const String defaultVendorsEndpoint = String.fromEnvironment(
  'VENDORS_ENDPOINT',
  defaultValue: '/get vendors',
);

class VendorApiException implements Exception {
  const VendorApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class VendorApiService {
  VendorApiService({
    this.baseUrl = defaultApiBaseUrl,
    this.vendorsEndpoint = defaultVendorsEndpoint,
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  final String baseUrl;
  final String vendorsEndpoint;
  final http.Client _httpClient;

  Future<PaginatedVendors> getVendors({
    required int page,
    int limit = 10,
    String? location,
    String? currencyCode,
  }) async {
    final uri = _buildUri(
      queryParameters: {
        'page': '$page',
        'limit': '$limit',
        if (location != null && location.trim().isNotEmpty)
          'location': location.trim(),
        if (currencyCode != null && currencyCode.trim().isNotEmpty)
          'currency': currencyCode.trim().toUpperCase(),
      },
    );

    try {
      final response = await _httpClient
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 12));

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw VendorApiException(
          'Vendor request failed with status ${response.statusCode}.',
        );
      }

      final decoded = response.body.trim().isEmpty
          ? <String, dynamic>{}
          : jsonDecode(response.body);
      final pageResult = PaginatedVendors.fromJson(decoded);
      if (pageResult.vendors.isEmpty) return mockVendorPage(page, currencyCode);
      return pageResult.copyWithVendors(
        pageResult.vendors.map(_withAbsoluteImageUrl).toList(),
      );
    } on TimeoutException {
      return mockVendorPage(page, currencyCode);
    } on FormatException {
      return mockVendorPage(page, currencyCode);
    } on http.ClientException {
      // No backend reachable (demo mode) — serve sample vendors so the
      // marketplace renders populated instead of empty.
      return mockVendorPage(page, currencyCode);
    }
  }

  Uri _buildUri({required Map<String, String> queryParameters}) {
    final base = Uri.parse(baseUrl);
    final endpoint = vendorsEndpoint.startsWith('/')
        ? vendorsEndpoint
        : '/$vendorsEndpoint';
    final path = '${_trimTrailingSlash(base.path)}$endpoint';

    return base.replace(
      path: path,
      queryParameters: {...base.queryParameters, ...queryParameters},
    );
  }

  MarketplaceVendor _withAbsoluteImageUrl(MarketplaceVendor vendor) {
    if (vendor.imageUrl.isEmpty) return vendor;

    final imageUri = Uri.tryParse(vendor.imageUrl);
    if (imageUri == null || imageUri.hasScheme) return vendor;

    return vendor.copyWith(
      imageUrl: Uri.parse(baseUrl).resolve(vendor.imageUrl).toString(),
    );
  }
}

String _trimTrailingSlash(String value) {
  if (value.endsWith('/')) return value.substring(0, value.length - 1);
  return value;
}

/// Sample marketplace vendors used when no backend is reachable (demo mode),
/// so the customer app renders with real content and photos. Page 1 returns
/// the full set; later pages are empty so infinite-scroll terminates cleanly.
/// Sourced from the shared [marketplaceCatalog] so browse and detail agree.
PaginatedVendors mockVendorPage(int page, String? currencyCode) {
  if (page > 1) {
    return PaginatedVendors(vendors: const [], page: page, limit: 0, hasNextPage: false);
  }
  final currency = (currencyCode == null || currencyCode.trim().isEmpty)
      ? 'ILS'
      : currencyCode.trim().toUpperCase();
  final vendors = marketplaceVendors(currency);
  return PaginatedVendors(
    vendors: vendors,
    page: 1,
    limit: vendors.length,
    hasNextPage: false,
  );
}
