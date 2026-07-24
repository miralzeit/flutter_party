import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/vendor_api_service.dart';

final vendorApiServiceProvider = Provider<VendorApiService>((ref) {
  return VendorApiService();
});

/// Currently selected browse category (a marketplace category label), or null
/// for "all". Set by the home category chips; read by the vendor list.
final selectedCategoryProvider = StateProvider<String?>((ref) => null);
