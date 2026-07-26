import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import '../../shared/currency_rates.dart';
import '../../user/providers/currency_provider.dart';
import '../models/business.dart';
import '../screens/location_picker_screen.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import '../utils/price_format.dart';
import 'field_label.dart';
import 'photo_upload.dart';

/// The business form's fields, extracted out of a Scaffold/AppBar/submit-
/// button shell so it can be embedded two places with the same logic and
/// validation: [AddBusinessScreen] (its own screen, own Save button) and the
/// onboarding wizard's "Your business" step (wizard chrome, "Next" button).
///
/// Callers hold a `GlobalKey<BusinessFormFieldsState>` and call
/// [BusinessFormFieldsState.validateAndApply] from their own submit action.
class BusinessFormFields extends ConsumerStatefulWidget {
  const BusinessFormFields({super.key, this.initial});

  /// Existing business to prefill from, when editing.
  final Business? initial;

  @override
  ConsumerState<BusinessFormFields> createState() => BusinessFormFieldsState();
}

class BusinessFormFieldsState extends ConsumerState<BusinessFormFields> {
  final _formKey = GlobalKey<FormState>();
  late final _nameCtrl = TextEditingController(text: widget.initial?.name ?? '');
  late final _descriptionCtrl = TextEditingController(text: widget.initial?.description ?? '');
  /// Prices are stored in the base currency but entered in the selected one,
  /// so the field is seeded with a converted value. [_initialPriceText] keeps
  /// the seed so an untouched field can write the stored amount straight back
  /// instead of round-tripping it through two conversions and drifting.
  late final String _initialPriceText =
      priceFieldText(widget.initial?.basePrice, ref.read(currencyProvider));
  late final _priceCtrl = TextEditingController(text: _initialPriceText);
  late final _cityCtrl = TextEditingController(text: widget.initial?.location ?? '');
  late final _addressCtrl = TextEditingController(text: widget.initial?.address ?? '');
  late final _hoursCtrl = TextEditingController(text: widget.initial?.businessHours ?? '');
  late final _capacityCtrl = TextEditingController(text: widget.initial?.capacity?.toString() ?? '');
  // business-level WhatsApp removed — prefer vendor personal WhatsApp
  late final _instagramCtrl = TextEditingController(text: widget.initial?.instagram ?? '');
  late final _facebookCtrl = TextEditingController(text: widget.initial?.facebook ?? '');
  late String _category = widget.initial?.category ?? businessCategories.first;
  late int _photoCount = widget.initial?.photoCount ?? 0;

  /// The pinned map position, or null when the vendor hasn't picked one.
  late LatLng? _mapPoint = widget.initial?.hasCoordinates ?? false
      ? LatLng(widget.initial!.latitude!, widget.initial!.longitude!)
      : null;

  Future<void> _pickLocation() async {
    final picked = await Navigator.of(context).push<LatLng>(
      MaterialPageRoute(builder: (_) => LocationPickerScreen(initial: _mapPoint)),
    );
    if (picked != null && mounted) setState(() => _mapPoint = picked);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descriptionCtrl.dispose();
    _priceCtrl.dispose();
    _cityCtrl.dispose();
    _addressCtrl.dispose();
    _hoursCtrl.dispose();
    _capacityCtrl.dispose();
    // no whatsapp controller to dispose
    _instagramCtrl.dispose();
    _facebookCtrl.dispose();
    super.dispose();
  }

  /// The entered price converted back to the base currency for storage, or the
  /// untouched original when the vendor never edited the field.
  double? get _basePriceInShekels {
    final text = _priceCtrl.text.trim();
    if (text == _initialPriceText) return widget.initial?.basePrice;
    final entered = double.tryParse(text);
    return entered == null ? null : toShekels(entered, ref.read(currencyProvider));
  }

  /// Validates the form and, if valid, writes the entered values onto
  /// [target] (mutated in place, matching how every other form in this app
  /// applies its edits). Returns whether the form was valid.
  bool validateAndApply(Business target) {
    if (!_formKey.currentState!.validate()) return false;
    target
      ..name = _nameCtrl.text.trim()
      ..category = _category
      ..description = _descriptionCtrl.text.trim()
      ..basePrice = _basePriceInShekels
      ..location = _cityCtrl.text.trim()
      ..address = _addressCtrl.text.trim()
      ..latitude = _mapPoint?.latitude
      ..longitude = _mapPoint?.longitude
      ..businessHours = _hoursCtrl.text.trim()
      ..capacity = int.tryParse(_capacityCtrl.text.trim())
      ..instagram = _instagramCtrl.text.trim()
      ..facebook = _facebookCtrl.text.trim()
      ..photoCount = _photoCount;
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FieldLabel('Business Name'),
          TextFormField(
            controller: _nameCtrl,
            decoration: const InputDecoration(hintText: 'Example: Nissan Hall'),
            validator: (value) => (value == null || value.trim().isEmpty) ? 'Please enter a business name.' : null,
          ),
          const SizedBox(height: 20),
          const FieldLabel('Category'),
          DropdownButtonFormField<String>(
            initialValue: _category,
            items: [
              for (final category in businessCategories) DropdownMenuItem(value: category, child: Text(category)),
            ],
            onChanged: (value) => setState(() => _category = value ?? _category),
          ),
          const SizedBox(height: 20),
          const FieldLabel('City'),
          TextFormField(
            controller: _cityCtrl,
            decoration: const InputDecoration(hintText: 'Bethlehem'),
          ),
          const SizedBox(height: 20),
          const FieldLabel('Address (Optional)'),
          TextFormField(
            controller: _addressCtrl,
            decoration: const InputDecoration(hintText: 'Street, building, floor...'),
          ),
          const SizedBox(height: 20),
          const FieldLabel('Location on Map (Optional)'),
          _LocationPickerField(
            point: _mapPoint,
            onPick: _pickLocation,
            onClear: _mapPoint == null ? null : () => setState(() => _mapPoint = null),
          ),
          const SizedBox(height: 20),
          const FieldLabel('Business Hours (Optional)'),
          TextFormField(
            controller: _hoursCtrl,
            decoration: const InputDecoration(hintText: 'Example: Mon–Sat, 9am–9pm'),
          ),
          const SizedBox(height: 20),
          const FieldLabel('Capacity — Guests (Optional)'),
          TextFormField(
            controller: _capacityCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(hintText: 'Example: 400'),
            validator: (value) {
              if (value == null || value.trim().isEmpty) return null;
              return int.tryParse(value.trim()) == null ? 'Enter a whole number.' : null;
            },
          ),
          const SizedBox(height: 20),
          // Business WhatsApp moved to vendor profile; omit duplicate field.
          const FieldLabel('Description'),
          TextFormField(
            controller: _descriptionCtrl,
            minLines: 3,
            maxLines: 5,
            maxLength: 300,
            decoration: const InputDecoration(hintText: 'Describe your business'),
          ),
          const SizedBox(height: 20),
          const FieldLabel('Base Price (Optional)'),
          TextFormField(
            controller: _priceCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(prefixText: '${vendorCurrencySymbol(ref, context)} ', hintText: '4000'),
            validator: (value) {
              if (value == null || value.trim().isEmpty) return null;
              return double.tryParse(value.trim()) == null ? 'Enter a valid number.' : null;
            },
          ),
          const SizedBox(height: 20),
          const FieldLabel('Instagram Handle (Optional)'),
          TextFormField(
            controller: _instagramCtrl,
            decoration: const InputDecoration(hintText: '@yourbusiness'),
          ),
          const SizedBox(height: 20),
          const FieldLabel('Facebook Page (Optional)'),
          TextFormField(
            controller: _facebookCtrl,
            decoration: const InputDecoration(hintText: 'facebook.com/yourbusiness'),
          ),
          const SizedBox(height: 20),
          UploadPhotosBox(
            label: 'Business Photos',
            count: _photoCount,
            onUpload: () => setState(() => _photoCount += 1),
          ),
        ],
      ),
    );
  }
}

/// The "Location on Map" form control: a button that opens the picker, and
/// once a pin exists, a small preview of it plus the saved coordinates.
class _LocationPickerField extends StatelessWidget {
  const _LocationPickerField({
    required this.point,
    required this.onPick,
    required this.onClear,
  });

  final LatLng? point;
  final VoidCallback onPick;

  /// Null when there's nothing to clear, which also disables the button.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final selected = point;

    if (selected == null) {
      return OutlinedButton.icon(
        onPressed: onPick,
        icon: const Icon(Icons.map_outlined),
        label: const Text('Select on Map'),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          foregroundColor: cs.primary,
          side: BorderSide(color: cs.outlineVariant),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Tapping the preview reopens the picker — the obvious gesture once a
        // map is on screen, rather than hunting for the button below it.
        InkWell(
          onTap: onPick,
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: LocationPreviewMap(point: selected),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.place_outlined, size: 16, color: cs.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '${selected.latitude.toStringAsFixed(4)}, '
                '${selected.longitude.toStringAsFixed(4)}',
                style: AppTextStyles.labelSm(color: cs.onSurfaceVariant),
              ),
            ),
            TextButton(onPressed: onPick, child: const Text('Change')),
            TextButton(
              onPressed: onClear,
              style: TextButton.styleFrom(foregroundColor: cs.error),
              child: const Text('Remove'),
            ),
          ],
        ),
      ],
    );
  }
}
