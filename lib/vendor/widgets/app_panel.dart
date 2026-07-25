import 'package:flutter/material.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';

/// The single text size used for all in-panel content (titles, values,
/// labels, body). Panels differentiate by weight and color, not size, so
/// text reads at one consistent scale across every panel in the app.
const double kPanelTextSize = 15;

/// Visual weight of an [AppPanel] — governs hierarchy, not layout.
///
/// * [normal] — the default bordered white surface for supporting content.
/// * [primary] — an accented, elevated gradient panel for the single most
///   important block on a screen (hero/KPI). Use sparingly.
/// * [tonal] — a subtle tinted surface for grouped/secondary content.
enum AppPanelEmphasis { normal, primary, tonal }

/// The one card/panel used across the app. Every screen composes its content
/// with this instead of hand-rolling a `Container(decoration: …)`, so radius,
/// padding, border, background, header layout, typography, dividers, and the
/// loading/empty states are identical everywhere.
///
/// Slots (all optional): [leadingIcon], [title], [subtitle], [trailing]
/// action, [child] content, and a [footer] (separated by a hairline divider).
/// Set [isLoading]/[isEmpty] to render the shared loading/empty states in the
/// body while keeping the header. Provide [onTap] to make the whole panel a
/// pressable surface with the standard ink/press feedback.
class AppPanel extends StatelessWidget {
  const AppPanel({
    super.key,
    this.title,
    this.subtitle,
    this.leadingIcon,
    this.trailing,
    this.child,
    this.footer,
    this.onTap,
    this.emphasis = AppPanelEmphasis.normal,
    this.padding = const EdgeInsets.all(20),
    this.isLoading = false,
    this.isEmpty = false,
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyMessage,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  });

  final String? title;
  final String? subtitle;
  final IconData? leadingIcon;
  final Widget? trailing;
  final Widget? child;
  final Widget? footer;
  final VoidCallback? onTap;
  final AppPanelEmphasis emphasis;
  final EdgeInsetsGeometry padding;
  final bool isLoading;
  final bool isEmpty;
  final IconData emptyIcon;
  final String? emptyMessage;
  final CrossAxisAlignment crossAxisAlignment;

  static const BorderRadius _radius = BorderRadius.all(Radius.circular(AppRadius.lg));

  bool get _isPrimary => emphasis == AppPanelEmphasis.primary;
  bool get _hasHeader => title != null || leadingIcon != null || trailing != null;
  bool get _hasBody => isLoading || isEmpty || child != null;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: crossAxisAlignment,
      children: [
        if (_hasHeader) _Header(panel: this),
        if (_hasHeader && _hasBody) const SizedBox(height: 16),
        if (_hasBody) _body(cs),
        if (footer != null) ...[
          const SizedBox(height: 16),
          Divider(
            height: 1,
            thickness: 1,
            color: (_isPrimary ? cs.onPrimary : cs.outlineVariant)
                .withValues(alpha: _isPrimary ? 0.25 : 0.6),
          ),
          const SizedBox(height: 16),
          footer!,
        ],
      ],
    );

    final panel = Container(
      padding: padding,
      decoration: _decoration(cs),
      child: content,
    );

    if (onTap == null) return panel;
    return Material(
      type: MaterialType.transparency,
      borderRadius: _radius,
      child: InkWell(onTap: onTap, borderRadius: _radius, child: panel),
    );
  }

  BoxDecoration _decoration(ColorScheme cs) {
    switch (emphasis) {
      case AppPanelEmphasis.primary:
        // Self-gradient off the theme primary so the hero panel adapts to
        // brightness while [cs.onPrimary] content stays readable on both stops.
        return BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [cs.primary, Color.lerp(cs.primary, Colors.black, 0.18)!],
          ),
          borderRadius: _radius,
          boxShadow: [
            BoxShadow(
              color: cs.primary.withValues(alpha: 0.22),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        );
      case AppPanelEmphasis.tonal:
        return BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: _radius,
        );
      case AppPanelEmphasis.normal:
        return BoxDecoration(
          color: cs.surfaceContainerLowest,
          borderRadius: _radius,
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.5)),
        );
    }
  }

  Widget _body(ColorScheme cs) {
    if (isLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 28),
        child: Center(
          child: SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: _isPrimary ? cs.onPrimary : cs.primary,
            ),
          ),
        ),
      );
    }
    if (isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            Icon(emptyIcon, size: 34, color: cs.outline),
            const SizedBox(height: 10),
            Text(
              emptyMessage ?? 'Nothing here yet.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMd(),
            ),
          ],
        ),
      );
    }
    return child ?? const SizedBox.shrink();
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.panel});

  final AppPanel panel;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isPrimary = panel._isPrimary;
    final titleColor = isPrimary ? cs.onPrimary : cs.onSurface;
    final subtitleColor =
        isPrimary ? cs.onPrimary.withValues(alpha: 0.85) : cs.onSurfaceVariant;

    return Row(
      children: [
        if (panel.leadingIcon != null) ...[
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (isPrimary ? cs.onPrimary : cs.primary)
                  .withValues(alpha: isPrimary ? 0.18 : 0.10),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(
              panel.leadingIcon,
              size: 20,
              color: isPrimary ? cs.onPrimary : cs.primary,
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (panel.title != null)
                Text(
                  panel.title!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  // Unified in-panel text size (see [kPanelTextSize]); weight,
                  // not size, carries the hierarchy.
                  style: AppTextStyles.labelMd(color: titleColor)
                      .copyWith(fontSize: kPanelTextSize, fontWeight: FontWeight.w600),
                ),
              if (panel.subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  panel.subtitle!,
                  style: AppTextStyles.labelSm(color: subtitleColor).copyWith(fontSize: kPanelTextSize),
                ),
              ],
            ],
          ),
        ),
        if (panel.trailing != null) ...[
          const SizedBox(width: 12),
          panel.trailing!,
        ],
      ],
    );
  }
}
