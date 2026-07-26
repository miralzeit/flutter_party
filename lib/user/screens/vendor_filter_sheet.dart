import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/service_areas.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import '../models/marketplace_vendor.dart';
import '../providers/vendor_filter_provider.dart';

/// The marketplace filter sheet. Reads the vendors currently loaded to derive
/// realistic bounds (price range, cities) so every control maps to real data.
class VendorFilterSheet extends ConsumerStatefulWidget {
  const VendorFilterSheet({super.key, required this.vendors});

  final List<MarketplaceVendor> vendors;

  static Future<void> show(
    BuildContext context, {
    required List<MarketplaceVendor> vendors,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => VendorFilterSheet(vendors: vendors),
    );
  }

  @override
  ConsumerState<VendorFilterSheet> createState() => _VendorFilterSheetState();
}

class _VendorFilterSheetState extends ConsumerState<VendorFilterSheet> {
  late VendorFilters _draft;
  late double _priceFloor;
  late double _priceCeil;
  late List<String> _locations;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(vendorFiltersProvider);

    final prices = widget.vendors
        .map((v) => v.priceAmount)
        .whereType<double>()
        .toList()
      ..sort();
    _priceFloor = prices.isEmpty ? 0 : prices.first.floorToDouble();
    _priceCeil = prices.isEmpty ? 10000 : prices.last.ceilToDouble();
    if (_priceCeil <= _priceFloor) _priceCeil = _priceFloor + 1000;

    // Same source as the browse row's city picker, so the two never disagree
    // about which cities exist — and so Cities stays usable before any vendor
    // has loaded.
    _locations = browsableCities(widget.vendors.map((v) => v.location));
  }

  @override
  Widget build(BuildContext context) {
    final currentPrice = RangeValues(
      _draft.minPrice ?? _priceFloor,
      _draft.maxPrice ?? _priceCeil,
    );

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Filters',
                      style: AppTextStyles.headlineMd(color: context.palette.eventBlack)
                          .copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => _draft = _draft.clearedKeepingCategory()),
                    child: Text(
                      'Reset',
                      style: AppTextStyles.labelMd(color: context.palette.eventAccent)
                          .copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _label('Sort by'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final sort in VendorSort.values)
                    _chip(
                      label: sort.label,
                      selected: _draft.sort == sort,
                      onTap: () => setState(() => _draft = _draft.copyWith(sort: sort)),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: _label('Price range')),
                  Text(
                    '${_money(currentPrice.start)} – ${_money(currentPrice.end)}',
                    style: AppTextStyles.labelSm(color: context.palette.eventMutedForeground),
                  ),
                ],
              ),
              RangeSlider(
                values: RangeValues(
                  currentPrice.start.clamp(_priceFloor, _priceCeil),
                  currentPrice.end.clamp(_priceFloor, _priceCeil),
                ),
                min: _priceFloor,
                max: _priceCeil,
                divisions: 20,
                activeColor: context.palette.eventPrimary,
                labels: RangeLabels(_money(currentPrice.start), _money(currentPrice.end)),
                onChanged: (values) => setState(() {
                  _draft = _draft.copyWith(
                    minPrice: values.start <= _priceFloor ? null : values.start,
                    maxPrice: values.end >= _priceCeil ? null : values.end,
                  );
                }),
              ),
              const SizedBox(height: 12),
              _label('Minimum guest capacity'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chip(
                    label: 'Any',
                    selected: _draft.minCapacity == null,
                    onTap: () => setState(() => _draft = _draft.copyWith(minCapacity: null)),
                  ),
                  for (final cap in const [100, 200, 300, 500])
                    _chip(
                      label: '$cap+',
                      selected: _draft.minCapacity == cap,
                      onTap: () => setState(() => _draft = _draft.copyWith(minCapacity: cap)),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              _label('Minimum rating'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _chip(
                    label: 'Any',
                    selected: _draft.minRating == null,
                    onTap: () => setState(() => _draft = _draft.copyWith(minRating: null)),
                  ),
                  for (final rating in const [4.0, 4.5, 4.8])
                    _chip(
                      label: '★ $rating+',
                      selected: _draft.minRating == rating,
                      onTap: () => setState(() => _draft = _draft.copyWith(minRating: rating)),
                    ),
                ],
              ),
              if (_locations.isNotEmpty) ...[
                const SizedBox(height: 20),
                _label('Cities'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _chip(
                      label: 'All cities',
                      selected: _draft.locations.isEmpty,
                      onTap: () => setState(
                        () => _draft = _draft.copyWith(locations: const {}),
                      ),
                    ),
                    // Multi-select, matching the browse row's city picker —
                    // tapping toggles rather than replacing the selection.
                    for (final city in _locations)
                      _chip(
                        label: city,
                        selected: _draft.locations.contains(city),
                        onTap: () => setState(() {
                          final next = {..._draft.locations};
                          if (!next.remove(city)) next.add(city);
                          _draft = _draft.copyWith(locations: next);
                        }),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: context.palette.eventPrimary,
                    foregroundColor: AppColors.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                    ),
                  ),
                  onPressed: () {
                    ref.read(vendorFiltersProvider.notifier).state = _draft;
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'Show results',
                    style: AppTextStyles.labelMd(color: AppColors.onPrimary)
                        .copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Text(
          text,
          style: AppTextStyles.labelMd(color: context.palette.eventBlack)
              .copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
        ),
      );

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: context.palette.eventPrimary,
      backgroundColor: context.palette.eventMutedBackground,
      side: BorderSide.none,
      labelStyle: AppTextStyles.labelMd(
        color: selected ? AppColors.onPrimary : context.palette.eventBlack,
      ).copyWith(fontWeight: FontWeight.w600),
      showCheckmark: false,
    );
  }

  String _money(double value) {
    final rounded = value.round();
    if (rounded >= 1000) {
      final k = rounded / 1000;
      return '${k.toStringAsFixed(k.truncateToDouble() == k ? 0 : 1)}k';
    }
    return '$rounded';
  }
}
