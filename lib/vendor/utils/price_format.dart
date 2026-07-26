import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../shared/currency_rates.dart';
import '../../user/providers/currency_provider.dart';
import '../../user/utils/currency_formatter.dart';

/// Price label in the currency picked in vendor Settings → Preferences.
///
/// [shekels] is a stored base-currency amount; it is converted to the selected
/// currency before formatting. Reads the same [currencyProvider] the customer
/// app uses, so switching currency in either panel updates both. Whole units
/// only — vendors enter round prices, so ".00" would just be noise on a card.
String formatVendorPrice(num shekels, WidgetRef ref, BuildContext context) {
  final currencyCode = ref.watch(currencyProvider);
  return formatCurrencyCompact(
    fromShekels(shekels, currencyCode),
    currencyCode,
    Localizations.localeOf(context),
  );
}

/// Bare symbol for the selected currency ("₪", "$"), for the prefix and hint
/// text on price input fields where a full formatted amount doesn't fit.
String vendorCurrencySymbol(WidgetRef ref, BuildContext context) {
  final currencyCode = ref.watch(currencyProvider);
  return NumberFormat.simpleCurrency(
    locale: Localizations.localeOf(context).toLanguageTag(),
    name: currencyCode,
  ).currencySymbol;
}
