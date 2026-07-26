import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/admin_category.dart';
import '../models/admin_review.dart';
import '../models/admin_user.dart';
import '../models/admin_vendor.dart';
import '../models/audit_log_entry.dart';
import '../models/dashboard_stats.dart';
import '../models/vendor_analytics.dart';
import '../models/vendor_application.dart';

/// The 8 sidebar destinations. Checklists/Broadcast/Settings have no
/// detailed spec — they're stubbed placeholder screens so the IA matches
/// the design's nav list.
enum AdminSection { overview, vendors, categories, reviews, analytics, checklists, broadcast, settings }

final adminSectionProvider = StateProvider<AdminSection>((ref) => AdminSection.overview);

/// Set by Overview's stat-card deep links right before switching
/// [adminSectionProvider] to `vendors`, so the Vendors screen opens on the
/// right status tab instead of always defaulting to "All".
final vendorsInitialFilterProvider = StateProvider<VendorStatus?>((ref) => null);

/// Same idea for Reviews — set before switching to `reviews` so it opens
/// straight on the "Reported" tab.
final reviewsShowReportedOnlyProvider = StateProvider<bool>((ref) => false);

/// The signed-in admin. There is no admin auth service yet, so nobody is
/// signed in and this stays null — the shell and Overview fall back to a
/// generic label, and audit entries record an unknown actor.
final currentAdminProvider = Provider<AdminUser?>((ref) => null);

/// Actor name recorded on audit entries when no admin is signed in.
const String _unknownActor = 'Unknown';

/// Every state-changing admin action appends here — actor, timestamp, and
/// what happened — per the audit-logging requirement.
class AuditLogNotifier extends Notifier<List<AuditLogEntry>> {
  @override
  List<AuditLogEntry> build() => [];

  void log(String action, {String targetLabel = '', String? note}) {
    final actor = ref.read(currentAdminProvider)?.name ?? _unknownActor;
    state = [
      AuditLogEntry(action: action, actor: actor, targetLabel: targetLabel, note: note),
      ...state,
    ];
  }
}

final auditLogProvider = NotifierProvider<AuditLogNotifier, List<AuditLogEntry>>(AuditLogNotifier.new);

/// The live vendor directory. No admin vendors endpoint exists yet, so this
/// starts empty; approving an application still appends to it in-session.
class VendorsNotifier extends Notifier<List<AdminVendor>> {
  @override
  List<AdminVendor> build() => [];

  void _touch() => state = [...state];

  void setStatus(String vendorId, VendorStatus status, {String? reason}) {
    final vendor = state.firstWhere((v) => v.id == vendorId);
    vendor.status = status;
    vendor.updatedAt = DateTime.now();
    _touch();
    ref.read(auditLogProvider.notifier).log(
          'vendor.${status.name}',
          targetLabel: vendor.businessName,
          note: reason,
        );
  }
}

final vendorsProvider = NotifierProvider<VendorsNotifier, List<AdminVendor>>(VendorsNotifier.new);

/// Pending vendor applications. Awaiting an applications endpoint.
class ApplicationsNotifier extends Notifier<List<VendorApplication>> {
  @override
  List<VendorApplication> build() => [];

  void _touch() => state = [...state];

  void _appendTimeline(VendorApplication application, String label, String actor, {String note = ''}) {
    application.timeline = [
      ...application.timeline,
      ApplicationTimelineEvent(label: label, actor: actor, note: note),
    ];
  }

  void approve(String applicationId) {
    final application = state.firstWhere((a) => a.id == applicationId);
    final actor = ref.read(currentAdminProvider)?.name ?? _unknownActor;
    application.stage = ApplicationStage.approved;
    application.decidedAt = DateTime.now();
    application.decidedBy = actor;
    _appendTimeline(application, 'Approved', actor);
    // Promote the application into the live vendor directory.
    ref.read(vendorsProvider.notifier).state = [
      ...ref.read(vendorsProvider),
      AdminVendor(
        id: application.vendorId,
        businessName: application.businessName,
        category: application.category,
        city: application.city,
        neighborhood: application.neighborhood,
        status: VendorStatus.active,
      ),
    ];
    _touch();
    ref.read(auditLogProvider.notifier).log('application.approved', targetLabel: application.businessName);
  }

  void reject(String applicationId, {required String reason}) {
    final application = state.firstWhere((a) => a.id == applicationId);
    final actor = ref.read(currentAdminProvider)?.name ?? _unknownActor;
    application.stage = ApplicationStage.rejected;
    application.decidedAt = DateTime.now();
    application.decidedBy = actor;
    application.rejectionReason = reason;
    _appendTimeline(application, 'Rejected', actor, note: reason);
    _touch();
    ref.read(auditLogProvider.notifier).log('application.rejected', targetLabel: application.businessName, note: reason);
  }

  void requestMoreInfo(String applicationId, {required String message}) {
    final application = state.firstWhere((a) => a.id == applicationId);
    final actor = ref.read(currentAdminProvider)?.name ?? _unknownActor;
    application.stage = ApplicationStage.infoRequested;
    _appendTimeline(application, 'Requested More Info', actor, note: message);
    _touch();
    ref.read(auditLogProvider.notifier).log('application.info_requested', targetLabel: application.businessName, note: message);
  }
}

final applicationsProvider = NotifierProvider<ApplicationsNotifier, List<VendorApplication>>(ApplicationsNotifier.new);

/// Marketplace categories. Awaiting a categories endpoint; categories added
/// through the admin UI live here for the session.
class CategoriesNotifier extends Notifier<List<AdminCategory>> {
  @override
  List<AdminCategory> build() => [];

  void _touch() => state = [...state];

  void upsert(AdminCategory category) {
    final index = state.indexWhere((c) => c.id == category.id);
    if (index == -1) {
      state = [...state, category];
    } else {
      state = [for (final c in state) if (c.id == category.id) category else c];
    }
    ref.read(auditLogProvider.notifier).log(index == -1 ? 'category.created' : 'category.updated', targetLabel: category.name);
  }

  void toggleActive(String categoryId) {
    final category = state.firstWhere((c) => c.id == categoryId);
    category.isActive = !category.isActive;
    _touch();
    ref.read(auditLogProvider.notifier).log(category.isActive ? 'category.activated' : 'category.deactivated', targetLabel: category.name);
  }

  void reorder(int oldIndex, int newIndex) {
    final list = [...state];
    if (newIndex > oldIndex) newIndex -= 1;
    final moved = list.removeAt(oldIndex);
    list.insert(newIndex, moved);
    for (var i = 0; i < list.length; i++) {
      list[i].displayOrder = i + 1;
    }
    state = list;
  }
}

final categoriesProvider = NotifierProvider<CategoriesNotifier, List<AdminCategory>>(CategoriesNotifier.new);

class ReviewsNotifier extends Notifier<List<AdminReview>> {
  /// Same key the customer app writes submitted reviews to, so a review posted
  /// on the customer side turns up in this moderation queue (within one device
  /// / browser profile) — closing the loop between "write" and "moderate".
  static const String _customerReviewsKey = 'eventflow.reviews';

  /// Starts empty — there is no reviews endpoint — and fills in with whatever
  /// the customer app has posted on this device.
  @override
  List<AdminReview> build() {
    _loadCustomerSubmitted();
    return [];
  }

  void _touch() => state = [...state];

  Future<void> _loadCustomerSubmitted() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_customerReviewsKey);
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      final submitted = <AdminReview>[];
      for (final item in decoded.whereType<Map>()) {
        final map = Map<String, dynamic>.from(item);
        submitted.add(AdminReview(
          id: (map['id'] ?? '').toString(),
          vendorName: (map['vendorName'] ?? '').toString(),
          reviewerName: (map['reviewerName'] ?? '').toString(),
          reviewerType: map['verified'] == true
              ? ReviewerType.verifiedGuest
              : ReviewerType.guest,
          rating: (map['rating'] is num) ? (map['rating'] as num).toInt() : 0,
          date: DateTime.tryParse((map['createdAt'] ?? '').toString()) ??
              DateTime.now(),
          body: (map['body'] ?? '').toString(),
        ));
      }
      final existingIds = state.map((r) => r.id).toSet();
      final fresh = submitted.where((r) => !existingIds.contains(r.id)).toList();
      if (fresh.isEmpty) return;
      state = [...fresh, ...state];
    } catch (_) {
      // Ignore a corrupt customer store — the seed queue still renders.
    }
  }

  void setModerationStatus(String reviewId, ModerationStatus status) {
    final review = state.firstWhere((r) => r.id == reviewId);
    final actor = ref.read(currentAdminProvider)?.name ?? _unknownActor;
    review.moderationStatus = status;
    review.moderatedBy = actor;
    review.moderatedAt = DateTime.now();
    if (status == ModerationStatus.published) review.reportReasons = [];
    _touch();
    ref.read(auditLogProvider.notifier).log('review.${status.name}', targetLabel: '${review.reviewerName} → ${review.vendorName}');
  }
}

final reviewsProvider = NotifierProvider<ReviewsNotifier, List<AdminReview>>(ReviewsNotifier.new);

/// Overview screen counts, derived from the lists above.
///
/// [DashboardStats.totalUsers] is the one figure with no backing list — it
/// needs a users endpoint, so it reads zero until one exists.
final dashboardStatsProvider = Provider<DashboardStats>((ref) {
  final vendors = ref.watch(vendorsProvider);
  final applications = ref.watch(applicationsProvider);
  final reviews = ref.watch(reviewsProvider);
  return DashboardStats(
    totalUsers: 0,
    activeVendors: vendors.where((v) => v.status == VendorStatus.active).length,
    pendingApprovals: applications.where((a) => a.stage.isOpen).length,
    reportedReviews: reviews.where((r) => r.isReported && r.moderationStatus == ModerationStatus.published).length,
  );
});

/// Per-vendor analytics for the admin analytics screens. No endpoint yet, so
/// this resolves to null and those screens render their empty states.
final vendorAnalyticsProvider = Provider.family<VendorAnalytics?, String>(
  (ref, vendorId) => null,
);
