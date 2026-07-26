import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/business.dart';
import '../models/business_stats.dart';
import '../providers/business_providers.dart';
import '../providers/business_stats_provider.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_format.dart';
import '../widgets/app_panel.dart';
import '../widgets/metric_card.dart';
import 'report_review_screen.dart';

/// Tab 3 — "Analytics". A professional vendor dashboard: profile views
/// (total + recent trend + month-over-month chart), call/WhatsApp click and
/// favorite counters, a popular services/packages ranking, and the full
/// reviews list with a report-review action.
///
/// Every number comes from [businessStatsProvider]; until an analytics
/// endpoint exists it yields nothing and the tab shows its empty state.
class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  final _reportedReviews = <int>{};

  Future<void> _reportReview(int index, Review review) async {
    final reported = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ReportReviewScreen(review: review)),
    );
    if (reported == true) setState(() => _reportedReviews.add(index));
  }

  @override
  Widget build(BuildContext context) {
    final businesses = ref.watch(businessesProvider);
    final activeId = ref.watch(activeBusinessIdProvider);
    final business = activeBusinessOf(businesses, activeId);
    final stats = business == null ? null : ref.watch(businessStatsProvider(business.id));

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: switch ((business, stats)) {
              (null, _) => _message('Add a business first to see its analytics.'),
              (_, null) => _message(
                  'No analytics yet. Views, clicks and reviews will appear here once your listing starts getting traffic.',
                ),
              (final Business b, final BusinessStats s) => _content(b, s),
            },
          ),
        ),
      ),
    );
  }

  Widget _message(String text) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(text, textAlign: TextAlign.center, style: AppTextStyles.bodyMd()),
        ),
      );

  /// One consistent section header for the whole screen — matches the
  /// Dashboard's `headlineMd` section titles so the two tabs read as one app.
  Widget _sectionTitle(String text) => Text(text, style: AppTextStyles.headlineMd());

  Widget _content(Business business, BusinessStats stats) {
    final cs = Theme.of(context).colorScheme;
    final popular = stats.popular.take(5).toList();
    final totalPopularViews = stats.popular.fold<int>(0, (s, p) => s + p.views);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        const SizedBox(height: 4),
        _sectionTitle('Overview'),
        const SizedBox(height: 12),
        _MetricsGrid(items: [
          {'title': 'Profile Views', 'value': '${stats.totalProfileViews}', 'icon': Icons.remove_red_eye_outlined},
          {'title': 'Phone Clicks', 'value': '${stats.calls}', 'icon': Icons.call_outlined},
          {'title': 'WhatsApp Clicks', 'value': '${stats.whatsappClicks.total}', 'icon': Icons.chat_outlined},
          {'title': 'Wishlist Saves', 'value': '${stats.favorites.total}', 'icon': Icons.favorite_border},
          {'title': 'Reviews', 'value': '${stats.reviewsCount}', 'icon': Icons.star_outline},
          {'title': 'Package Views', 'value': '$totalPopularViews', 'icon': Icons.inventory_2_outlined},
        ]),
        const SizedBox(height: 28),
        _sectionTitle('Activity'),
        const SizedBox(height: 4),
        Text('Recent trends and engagement', style: AppTextStyles.bodyMd()),
        const SizedBox(height: 12),
        _MonthlyViewsChart(monthly: stats.monthlyViews),
        const SizedBox(height: 28),
        _sectionTitle('Popular Services & Packages'),
        const SizedBox(height: 12),
        if (popular.isEmpty)
          Text('Add services or packages to see what customers view most.', style: AppTextStyles.bodyMd())
        else
          AppPanel(
            emphasis: AppPanelEmphasis.tonal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                for (var i = 0; i < popular.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Text('${i + 1}', style: AppTextStyles.labelMd(color: cs.primary)),
                        const SizedBox(width: 12),
                        Expanded(child: Text(popular[i].name, style: AppTextStyles.bodyMd(color: cs.onSurface))),
                        Text('${popular[i].views} views', style: AppTextStyles.labelSm()),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 28),
        _sectionTitle('Reviews'),
        const SizedBox(height: 12),
        if (stats.reviews.isEmpty)
          Text('No reviews yet.', style: AppTextStyles.bodyMd())
        else
          for (var i = 0; i < stats.reviews.length; i++) ...[
            _ReviewCard(
              review: stats.reviews[i],
              reported: _reportedReviews.contains(i),
              onReport: () => _reportReview(i, stats.reviews[i]),
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }

}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({required this.items});

  final List<Map<String, dynamic>> items;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final cross = constraints.maxWidth >= 760 ? 3 : 2;
      final itemWidth = (constraints.maxWidth - (12 * (cross - 1))) / cross;
      return Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final it in items)
            SizedBox(width: itemWidth, child: MetricCard(label: it['title'] as String, value: it['value'] as String, icon: it['icon'] as IconData)),
        ],
      );
    });
  }
}

class _MonthlyViewsChart extends StatelessWidget {
  const _MonthlyViewsChart({required this.monthly});

  final List<MonthlyPoint> monthly;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final maxValue = monthly.fold(0, (max, point) => point.value > max ? point.value : max);
    final rawInterval = (maxValue / 4).ceilToDouble();
    final interval = rawInterval < 1 ? 1.0 : rawInterval;

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          minY: 0,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: interval,
            getDrawingHorizontalLine: (_) => FlLine(color: cs.outlineVariant, strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= monthly.length) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(monthly[index].month, style: AppTextStyles.labelSm()),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 36,
                interval: interval,
                getTitlesWidget: (value, meta) => Text('${value.toInt()}', style: AppTextStyles.labelSm()),
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => cs.onSurface,
              getTooltipItems: (spots) => [
                for (final spot in spots) LineTooltipItem('${spot.y.toInt()}', AppTextStyles.labelSm(color: cs.onPrimary)),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [for (var i = 0; i < monthly.length; i++) FlSpot(i.toDouble(), monthly[i].value.toDouble())],
              isCurved: true,
              color: cs.primary,
              barWidth: 3,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(show: true, color: cs.primaryContainer.withValues(alpha: 0.15)),
            ),
          ],
        ),
      ),
    );
  }
}

// Engagement grid removed — replaced by unified metrics grid in AnalyticsScreen.

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review, required this.reported, required this.onReport});

  final Review review;
  final bool reported;
  final VoidCallback onReport;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: cs.primary.withValues(alpha: 0.2),
                child: Text(review.initials, style: AppTextStyles.labelMd(color: cs.primary)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.customerName, style: AppTextStyles.labelMd()),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        for (var i = 0; i < 5; i++)
                          Icon(i < review.rating ? Icons.star : Icons.star_border, color: cs.tertiary, size: 14),
                        const SizedBox(width: 6),
                        Text(formatLongDate(review.date), style: AppTextStyles.labelSm()),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(review.text, style: AppTextStyles.bodyMd(color: cs.onSurface)),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: reported ? null : onReport,
              icon: Icon(reported ? Icons.flag : Icons.flag_outlined, size: 16),
              label: Text(reported ? 'Reported' : 'Report Review'),
              style: TextButton.styleFrom(foregroundColor: reported ? cs.outline : cs.error),
            ),
          ),
        ],
      ),
    );
  }
}
