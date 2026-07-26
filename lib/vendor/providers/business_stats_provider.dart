import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/business_stats.dart';

/// Analytics for one business, keyed by business id.
///
/// There is no analytics endpoint yet, so this resolves to null and the
/// Dashboard and Analytics tabs render their "no data yet" states rather than
/// inventing numbers. When the endpoint lands, fetch here — every widget that
/// consumes [BusinessStats] already reads the shape below unchanged.
final businessStatsProvider = Provider.family<BusinessStats?, String>(
  (ref, businessId) => null,
);
