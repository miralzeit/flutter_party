import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import 'app_panel.dart';

/// A single stat tile used in the Dashboard's quick-overview grid and the
/// Analytics metric grid: a tinted icon, a large number, and a muted label.
/// Built on the shared [AppPanel] so its surface, radius, border and padding
/// match every other panel in the app.
class MetricCard extends StatelessWidget {
  const MetricCard({super.key, required this.label, required this.value, this.icon});

  final String label;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      crossAxisAlignment: CrossAxisAlignment.start,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryContainer.withValues(alpha: .18),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, size: 18, color: AppColors.primary),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            value,
            style: AppTextStyles.statValue(color: AppColors.primary)
                .copyWith(fontSize: kPanelTextSize, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.labelSm().copyWith(fontSize: kPanelTextSize)),
        ],
      ),
    );
  }
}
