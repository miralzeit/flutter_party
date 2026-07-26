/// One day's worth of a trend line (e.g. profile views).
class TrendPoint {
  TrendPoint(this.date, this.value);

  final DateTime date;
  final int value;
}

/// One month's total for a month-over-month comparison chart.
class MonthlyPoint {
  MonthlyPoint(this.month, this.value);

  /// Short month label, e.g. "Jan".
  final String month;
  final int value;
}

/// A single row in a "Popular services/packages" ranked list.
class PopularItem {
  PopularItem(this.name, this.views);

  final String name;
  final int views;
}

/// Today / this-week / this-month / all-time totals for a single engagement
/// metric (WhatsApp clicks, favorites, ...) — the four numbers Analytics
/// shows side by side as stat cards.
class EngagementCounter {
  EngagementCounter({required this.today, required this.thisWeek, required this.thisMonth, required this.total});

  final int today;
  final int thisWeek;
  final int thisMonth;
  final int total;
}

/// A single customer review left on a business.
class Review {
  Review({required this.customerName, required this.rating, required this.date, required this.text});

  final String customerName;
  final int rating;
  final DateTime date;
  final String text;

  String get initials {
    final parts = customerName.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    return parts.length == 1 ? parts.first[0].toUpperCase() : (parts.first[0] + parts.last[0]).toUpperCase();
  }
}

/// Everything the Dashboard and Analytics tabs display that would normally
/// come from a backend: bookings, profile views, engagement counters and
/// reviews for a single business.
///
/// No analytics endpoint exists yet, so nothing constructs this today and
/// both tabs render their empty states. Wiring it up means fetching one of
/// these per business — the widgets already read every field below.
class BusinessStats {
  BusinessStats({
    required this.trend,
    required this.monthlyViews,
    required this.whatsappClicks,
    required this.calls,
    required this.favorites,
    required this.reviews,
    required this.popular,
  });

  final List<TrendPoint> trend;
  final List<MonthlyPoint> monthlyViews;
  final EngagementCounter whatsappClicks;
  final int calls;
  final EngagementCounter favorites;
  final List<Review> reviews;
  final List<PopularItem> popular;

  int get reviewsCount => reviews.length;

  double get avgRating {
    if (reviews.isEmpty) return 0.0;
    final sum = reviews.fold(0, (total, review) => total + review.rating);
    return double.parse((sum / reviews.length).toStringAsFixed(1));
  }

  int get totalProfileViews => trend.fold(0, (sum, point) => sum + point.value);

  /// Sums the trailing [days] of [trend], clamped so a short series can't
  /// produce a negative skip.
  int viewsForRange(int days) =>
      trend.skip((trend.length - days).clamp(0, trend.length)).fold(0, (sum, point) => sum + point.value);

  List<TrendPoint> trendForRange(int days) =>
      trend.skip((trend.length - days).clamp(0, trend.length)).toList();
}
