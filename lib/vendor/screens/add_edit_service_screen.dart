import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/currency_rates.dart';
import '../../user/providers/currency_provider.dart';
import '../models/business.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import '../utils/price_format.dart';
import '../widgets/field_label.dart';
import '../widgets/photo_upload.dart';

/// Screen 8 — "Add / Edit Service". The single most-reused screen in the
/// vendor flow: the same name/category/description/price/details form
/// works for any business type — vendors add their own free-form detail
/// rows (Capacity, Duration, Home Service, ...) via the "Add Detail" sheet.
class AddEditServiceScreen extends ConsumerStatefulWidget {
  const AddEditServiceScreen({super.key, this.initial, required this.onSubmit});

  final Service? initial;
  final ValueChanged<Service> onSubmit;

  @override
  ConsumerState<AddEditServiceScreen> createState() => _AddEditServiceScreenState();
}

class _AddEditServiceScreenState extends ConsumerState<AddEditServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nameCtrl = TextEditingController(text: widget.initial?.name ?? '');
  late final _descriptionCtrl = TextEditingController(text: widget.initial?.description ?? '');
  /// Prices are stored in the base currency but entered in the selected one,
  /// so the field is seeded with a converted value. [_initialPriceText] keeps
  /// the seed so an untouched field can write the stored amount straight back
  /// instead of round-tripping it through two conversions and drifting.
  late final String _initialPriceText =
      priceFieldText(widget.initial?.price, ref.read(currencyProvider));
  late final _priceCtrl = TextEditingController(text: _initialPriceText);
  late int _photoCount = widget.initial?.photoCount ?? 0;
  late final List<ServiceDetail> _details = [
    for (final d in widget.initial?.details ?? const <ServiceDetail>[]) ServiceDetail(label: d.label, value: d.value),
  ];

  bool get _isEditing => widget.initial != null;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descriptionCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _addDetail() async {
    final detail = await showModalBottomSheet<ServiceDetail>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _AddDetailSheet(),
    );
    if (detail != null) setState(() => _details.add(detail));
  }

  void _removeDetail(ServiceDetail detail) => setState(() => _details.remove(detail));

  /// The entered price converted back to the base currency for storage, or the
  /// untouched original when the vendor never edited the field.
  double? get _priceInShekels {
    final text = _priceCtrl.text.trim();
    if (text == _initialPriceText) return widget.initial?.price;
    final entered = double.tryParse(text);
    return entered == null ? null : toShekels(entered, ref.read(currencyProvider));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final service = widget.initial ?? Service(name: '');
    service
      ..name = _nameCtrl.text.trim()
      ..category = (widget.initial?.category ?? '')
      ..description = _descriptionCtrl.text.trim()
      ..price = _priceInShekels
      ..photoCount = _photoCount
      ..details = List.of(_details);
    widget.onSubmit(service);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Service' : 'Add Service')),
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const FieldLabel('Service Name'),
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(hintText: 'Example: Bridal Makeup'),
                      validator: (value) => (value == null || value.trim().isEmpty) ? 'Please enter a service name.' : null,
                    ),
                    const SizedBox(height: 20),
                    const FieldLabel('Description'),
                    TextFormField(
                      controller: _descriptionCtrl,
                      minLines: 3,
                      maxLines: 5,
                      decoration: const InputDecoration(hintText: 'Describe your service'),
                    ),
                    const SizedBox(height: 20),
                    const FieldLabel('Base Price (Optional)'),
                    TextFormField(
                      controller: _priceCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(prefixText: '${vendorCurrencySymbol(ref, context)} ', hintText: '120'),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return null;
                        return double.tryParse(value.trim()) == null ? 'Enter a valid number.' : null;
                      },
                    ),
                    const SizedBox(height: 20),
                    PhotoGridPicker(
                      label: 'Service Photos',
                      count: _photoCount,
                      onAdd: () => setState(() => _photoCount += 1),
                    ),
                    const SizedBox(height: 20),
                    const FieldLabel('Additional Details'),
                    if (_details.isEmpty)
                      Text('No details added yet.', style: AppTextStyles.bodyMd(color: Theme.of(context).colorScheme.outline).copyWith(fontStyle: FontStyle.italic))
                    else
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Column(
                          children: [
                            for (final detail in _details)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text.rich(
                                        TextSpan(
                                          children: [
                                            TextSpan(text: '${detail.label}: ', style: AppTextStyles.labelMd()),
                                            TextSpan(text: detail.value, style: AppTextStyles.bodyMd(color: Theme.of(context).colorScheme.onSurface)),
                                          ],
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Remove detail',
                                      onPressed: () => _removeDetail(detail),
                                      icon: Icon(Icons.close, size: 18, color: Theme.of(context).colorScheme.outline),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: _addDetail,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add Detail'),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _save,
                      style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.primary, foregroundColor: Theme.of(context).colorScheme.onPrimary),
                      child: const Text('Save Service'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Modal bottom sheet for adding one custom label/value [ServiceDetail] row
/// (e.g. "Max guests" / "300 people") to the parent form's detail list.
class _AddDetailSheet extends StatefulWidget {
  const _AddDetailSheet();

  @override
  State<_AddDetailSheet> createState() => _AddDetailSheetState();
}

class _AddDetailSheetState extends State<_AddDetailSheet> {
  final _labelCtrl = TextEditingController();
  final _valueCtrl = TextEditingController();

  @override
  void dispose() {
    _labelCtrl.dispose();
    _valueCtrl.dispose();
    super.dispose();
  }

  void _add() {
    if (_labelCtrl.text.trim().isEmpty || _valueCtrl.text.trim().isEmpty) return;
    Navigator.of(context).pop(ServiceDetail(label: _labelCtrl.text.trim(), value: _valueCtrl.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Add Detail', style: AppTextStyles.headlineMd()),
          const SizedBox(height: 16),
          const FieldLabel('Label'),
          TextField(
            controller: _labelCtrl,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(hintText: 'e.g. Max guests'),
          ),
          const SizedBox(height: 16),
          const FieldLabel('Value'),
          TextField(
            controller: _valueCtrl,
            onSubmitted: (_) => _add(),
            decoration: const InputDecoration(hintText: 'e.g. 300 people'),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _add,
            style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.primary, foregroundColor: Theme.of(context).colorScheme.onPrimary),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
