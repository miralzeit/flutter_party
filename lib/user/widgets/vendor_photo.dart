import 'package:flutter/material.dart';

import '../../shared/event_categories.dart';

/// Renders a vendor photo. When a real image URL is available it loads it;
/// otherwise it draws a deterministic branded gradient with the category icon.
///
/// This replaces the old `picsum.photos` seed URLs, which were an external
/// network dependency (and a licensing question) shipped as production code.
/// The gradient is derived from [seed] so each vendor gets a stable, distinct
/// placeholder without ever leaving the app.
class VendorPhoto extends StatelessWidget {
  const VendorPhoto({
    super.key,
    required this.seed,
    this.imageUrl = '',
    this.category = '',
    this.iconSize = 40,
  });

  final String seed;
  final String imageUrl;
  final String category;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isNotEmpty) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        alignment: Alignment.center,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : _gradient(context, loading: true),
        errorBuilder: (context, _, _) => _gradient(context),
      );
    }
    return _gradient(context);
  }

  Widget _gradient(BuildContext context, {bool loading = false}) {
    final hue = (seed.hashCode % 360).abs().toDouble();
    final base = HSLColor.fromAHSL(1, hue, 0.32, 0.42).toColor();
    final light = HSLColor.fromAHSL(1, (hue + 18) % 360, 0.30, 0.58).toColor();

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [base, light],
        ),
      ),
      child: Center(
        child: loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white70,
                ),
              )
            : Icon(
                category.isEmpty
                    ? Icons.storefront_rounded
                    : eventCategoryIcon(category),
                color: Colors.white.withValues(alpha: 0.85),
                size: iconSize,
              ),
      ),
    );
  }
}
