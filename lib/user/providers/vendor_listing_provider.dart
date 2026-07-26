import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../vendor/models/business.dart';

/// The full published listing behind a marketplace card, keyed by vendor id.
///
/// A marketplace card carries only summary fields; the detail screen renders
/// the complete [Business] a vendor built in the vendor panel. No endpoint
/// serves that by id yet, so this resolves to null and the detail screen shows
/// its "details unavailable" state. Fetch here once the endpoint exists.
final vendorListingProvider = Provider.family<Business?, String>(
  (ref, vendorId) => null,
);
