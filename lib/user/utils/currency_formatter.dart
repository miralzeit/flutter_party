import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

class Money {
  const Money({required this.amount, required this.currencyCode});

  final num amount;
  final String currencyCode;
}

String formatCurrency(
  num amount,
  String currencyCode,
  Locale locale, {
  String? fallbackCurrencyCode,
}) {
  final normalizedCurrency = currencyCode.trim().toUpperCase();
  final safeCurrency = normalizedCurrency.isEmpty
      ? (fallbackCurrencyCode ?? 'USD')
      : normalizedCurrency;
  final localeName = locale.toLanguageTag();

  return NumberFormat.currency(
    locale: localeName,
    name: safeCurrency,
  ).format(amount);
}

/// Whole-currency-unit variant of [formatCurrency], for the price labels on
/// listing/service/package cards. Vendors enter round prices ("4000"), so the
/// trailing ".00" is noise there — but the symbol still has to follow the
/// selected currency.
String formatCurrencyCompact(
  num amount,
  String currencyCode,
  Locale locale, {
  String? fallbackCurrencyCode,
}) {
  final normalizedCurrency = currencyCode.trim().toUpperCase();
  final safeCurrency = normalizedCurrency.isEmpty
      ? (fallbackCurrencyCode ?? 'USD')
      : normalizedCurrency;

  return NumberFormat.currency(
    locale: locale.toLanguageTag(),
    name: safeCurrency,
    decimalDigits: 0,
  ).format(amount);
}

String formatMoney(
  Money money,
  BuildContext context, {
  String? fallbackCurrencyCode,
}) {
  return formatCurrency(
    money.amount,
    money.currencyCode,
    Localizations.localeOf(context),
    fallbackCurrencyCode: fallbackCurrencyCode,
  );
}
