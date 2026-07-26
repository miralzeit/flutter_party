/// The cities customers can browse vendors in.
///
/// App configuration, in the same sense as the event-category taxonomy: it
/// defines where the marketplace operates, so the city picker has something to
/// offer before any vendor has loaded. It is always unioned with the cities of
/// the vendors the API actually returns, so a real listing in a city missing
/// from this list still becomes selectable.
///
/// Edit this list to change the coverage offered.
const List<String> kServiceAreaCities = [
  'Bethlehem',
  'Beit Jala',
  'Beit Sahour',
  'Jerusalem',
  'Ramallah',
  'Al-Bireh',
  'Hebron',
  'Nablus',
  'Jenin',
  'Jericho',
  'Tulkarm',
  'Qalqilya',
];

/// Every city worth offering: the configured service areas plus any city seen
/// on a real listing, de-duplicated case-insensitively (the configured
/// spelling wins) and sorted so the picker is stable between rebuilds.
List<String> browsableCities(Iterable<String> fromVendors) {
  final seen = <String, String>{};
  for (final city in [...kServiceAreaCities, ...fromVendors]) {
    final trimmed = city.trim();
    if (trimmed.isEmpty) continue;
    seen.putIfAbsent(trimmed.toLowerCase(), () => trimmed);
  }
  return seen.values.toList()
    ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
}
