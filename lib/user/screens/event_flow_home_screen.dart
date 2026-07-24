import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';
import '../models/marketplace_vendor.dart';
import '../providers/checklist_provider.dart';
import '../providers/currency_provider.dart';
import '../providers/event_provider.dart';
import '../providers/vendor_marketplace_provider.dart';
import '../providers/wishlist_provider.dart';
import '../../theme/app_colors.dart';
import '../utils/currency_formatter.dart';
import '../widgets/favorite_button.dart';
import '../widgets/skeleton.dart';
import 'favorites_screen.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import 'chat_screen.dart';
import 'checklist_screen.dart';
import 'create_wishlist_screen.dart';
import 'plan_your_event_screen.dart';
import 'profile_screen.dart';
import 'vendor_detail_screen.dart';
import 'wedding_registry_screen.dart';

class EventFlowHomeScreen extends StatelessWidget {
  const EventFlowHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.eventBackground,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: const [
            _HeaderBar(),
            SizedBox(height: 20),
            _HeroBanner(),
            SizedBox(height: 18),
            _SearchBar(),
            SizedBox(height: 28),
            _CategorySection(),
            SizedBox(height: 28),
            _VendorSection(),
          ],
        ),
      ),
      bottomNavigationBar: const _EventFlowBottomNav(),
    );
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            context.tr('common.eventflow'),
            style: AppTextStyles.headlineLgMobile(
              color: AppColors.eventBlack,
            ).copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
          ),
        ),
        _HeaderIconButton(
          icon: Icons.favorite_border_rounded,
          semanticLabel: 'Favorites',
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const FavoritesScreen()),
          ),
        ),
        const SizedBox(width: 8),
        _HeaderIconButton(
          icon: Icons.notifications_none_rounded,
          semanticLabel: 'Notifications',
          onTap: () => Navigator.of(context).pushNamed('/notifications'),
        ),
        const SizedBox(width: 8),
        _HeaderIconButton(
          icon: Icons.menu_rounded,
          semanticLabel: 'Menu',
          onTap: () => _openMenu(context),
        ),
      ],
    );
  }

  void _openMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in const [
              (Icons.person_outline_rounded, 'Profile', '/profile'),
              (Icons.notifications_none_rounded, 'Notifications', '/notifications'),
              (Icons.checklist_rounded, 'Checklist', '/checklist'),
              (Icons.help_outline_rounded, 'Help Center', '/help-center'),
            ])
              ListTile(
                leading: Icon(item.$1, color: AppColors.eventPrimary),
                title: Text(item.$2, style: AppTextStyles.labelMd(color: AppColors.eventBlack)),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  Navigator.of(context).pushNamed(item.$3);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.onTap,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.full),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: AppColors.eventDarkIcon, size: 26),
        ),
      ),
    );
  }
}

class _HeroBanner extends ConsumerWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeEvent = ref.watch(activeEventProvider);
    if (activeEvent == null) {
      return const _EmptyHeroCard();
    }

    return Column(
      children: [
        _ActiveEventHeroCard(event: activeEvent),
        const SizedBox(height: 14),
        _AddEventButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PlanYourEventScreen()),
            );
          },
        ),
      ],
    );
  }
}

class _EmptyHeroCard extends StatelessWidget {
  const _EmptyHeroCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.eventPrimary, AppColors.eventPrimaryLight],
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.eventShadow,
            blurRadius: 22,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.tr('home.empty_hero_title'),
            style: AppTextStyles.headlineLgMobile(
              color: AppColors.onPrimary,
            ).copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
          ),
          const SizedBox(height: 10),
          Text(
            context.tr('home.empty_hero_subtitle'),
            style: AppTextStyles.labelMd(
              color: AppColors.eventSoftText,
            ).copyWith(fontWeight: FontWeight.w500, letterSpacing: 0),
          ),
          const SizedBox(height: 20),
          TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PlanYourEventScreen()),
              );
            },
            style: TextButton.styleFrom(
              backgroundColor: AppColors.eventBackground,
              foregroundColor: AppColors.eventBlack,
              padding: const EdgeInsets.fromLTRB(8, 8, 18, 8),
              shape: const StadiumBorder(),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    color: AppColors.eventPrimary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: AppColors.onPrimary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  context.tr('home.start_planning'),
                  style: AppTextStyles.labelMd(
                    color: AppColors.eventBlack,
                  ).copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveEventHeroCard extends ConsumerWidget {
  const _ActiveEventHeroCard({required this.event});

  final ActiveEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final daysLeft = _daysUntil(event.eventDate);
    final savedWishlist = ref.watch(savedWishlistProvider);
    final checklistTasks = ref.watch(checklistTasksProvider);
    final completedTasks = checklistTasks
        .where((task) => task.isCompleted)
        .length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.eventPrimary, AppColors.eventPrimaryLight],
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.eventShadow,
            blurRadius: 22,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -22,
            child: Icon(
              Icons.event_available_rounded,
              size: 150,
              color: AppColors.onPrimary.withValues(alpha: 0.08),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppColors.onPrimary.withValues(alpha: 0.84),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  _taskBadgeText(
                    context,
                    completedTasks,
                    checklistTasks.length,
                  ),
                  style: AppTextStyles.labelSm(
                    color: AppColors.eventPrimary,
                  ).copyWith(fontWeight: FontWeight.w900, letterSpacing: 0.7),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                _countdownText(context, daysLeft),
                style: AppTextStyles.headlineLg(color: AppColors.onPrimary)
                    .copyWith(
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0,
                      height: 1.05,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                '${event.eventType} • ${_formatEventDate(context, event.eventDate)}',
                style: AppTextStyles.bodyMd(
                  color: AppColors.eventSoftText,
                ).copyWith(fontWeight: FontWeight.w500, letterSpacing: 0),
              ),
              const SizedBox(height: 24),
              _HeroActionButton(
                label: context.tr('home.view_checklist'),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ChecklistScreen(eventName: event.eventName),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              _HeroActionButton(
                label: savedWishlist == null
                    ? context.tr('home.create_wishlist')
                    : context.tr('home.view_wishlist'),
                icon: Icons.card_giftcard_rounded,
                translucent: true,
                onPressed: () {
                  if (savedWishlist == null) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const CreateWishlistScreen(),
                      ),
                    );
                    return;
                  }

                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => WeddingRegistryScreen(
                        wishlistName: savedWishlist.name,
                        initialItems: savedWishlist.items,
                        initialIsPrivate: savedWishlist.isPrivate,
                        showDemoItems: false,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroActionButton extends StatelessWidget {
  const _HeroActionButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.translucent = false,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final bool translucent;

  @override
  Widget build(BuildContext context) {
    final foreground = translucent
        ? AppColors.onPrimary
        : AppColors.eventPrimary;

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          backgroundColor: translucent
              ? AppColors.onPrimary.withValues(alpha: 0.18)
              : AppColors.onPrimary,
          foregroundColor: foreground,
          shape: const StadiumBorder(),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 19, color: foreground),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: AppTextStyles.labelMd(
                color: foreground,
              ).copyWith(fontWeight: FontWeight.w900, letterSpacing: 0),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddEventButton extends StatelessWidget {
  const _AddEventButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.add_rounded, size: 22),
        label: Text(context.tr('home.add_event')),
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.eventBackground,
          foregroundColor: AppColors.eventBlack,
          side: const BorderSide(color: AppColors.eventBorder, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          textStyle: AppTextStyles.labelMd(
            color: AppColors.eventBlack,
          ).copyWith(fontWeight: FontWeight.w900, letterSpacing: 0),
        ),
      ),
    );
  }
}

int _daysUntil(DateTime date) {
  final eventDate = DateUtils.dateOnly(date);
  final today = DateUtils.dateOnly(DateTime.now());
  final days = eventDate.difference(today).inDays;
  return days < 0 ? 0 : days;
}

String _countdownText(BuildContext context, int days) {
  if (days <= 0) return context.tr('home.today');
  return context.tr('home.days_left', {'count': days});
}

String _taskBadgeText(
  BuildContext context,
  int completedTasks,
  int totalTasks,
) {
  return context.tr('home.tasks_done', {
    'completed': completedTasks,
    'total': totalTasks,
  });
}

String _formatEventDate(BuildContext context, DateTime date) {
  final localeName = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMMMd(localeName).format(date);
}

class _SearchBar extends ConsumerWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.full),
        onTap: () => showSearch<void>(context: context, delegate: _VendorSearchDelegate(ref)),
        child: Container(
          height: 52,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: AppColors.eventMutedBackground,
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.search_rounded,
                color: AppColors.eventMutedForeground,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.tr('home.search_placeholder'),
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMd(
                    color: AppColors.eventMutedForeground,
                  ).copyWith(fontSize: 15, letterSpacing: 0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Live search over the vendor marketplace. Fetches one page of vendors once,
/// then filters locally by name/description as the user types.
class _VendorSearchDelegate extends SearchDelegate<void> {
  _VendorSearchDelegate(this.ref);

  final WidgetRef ref;
  Future<List<MarketplaceVendor>>? _future;

  Future<List<MarketplaceVendor>> _load() {
    return _future ??= ref
        .read(vendorApiServiceProvider)
        .getVendors(
          page: 1,
          limit: _VendorSection._pageLimit,
          location: _VendorSection._location,
          currencyCode: ref.read(currencyProvider),
        )
        .then((result) => result.vendors);
  }

  @override
  List<Widget> buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(icon: const Icon(Icons.clear), tooltip: 'Clear', onPressed: () => query = ''),
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back),
        tooltip: 'Back',
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) => _resultsList();

  @override
  Widget buildSuggestions(BuildContext context) => _resultsList();

  Widget _resultsList() {
    return FutureBuilder<List<MarketplaceVendor>>(
      future: _load(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(
            child: Padding(padding: EdgeInsets.all(28), child: CircularProgressIndicator()),
          );
        }
        final q = query.trim().toLowerCase();
        final all = snapshot.data ?? const <MarketplaceVendor>[];
        final matches = q.isEmpty
            ? all
            : all
                .where((v) =>
                    v.name.toLowerCase().contains(q) || v.description.toLowerCase().contains(q))
                .toList();
        if (matches.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Text('No vendors found.', style: AppTextStyles.bodyMd()),
            ),
          );
        }
        return ListView(
          children: [
            for (final vendor in matches)
              ListTile(
                leading: const Icon(Icons.storefront_outlined, color: AppColors.eventPrimary),
                title: Text(vendor.name, style: AppTextStyles.labelMd(color: AppColors.eventBlack)),
                subtitle: vendor.rating == null
                    ? null
                    : Text('★ ${vendor.rating!.toStringAsFixed(1)}', style: AppTextStyles.labelSm()),
                onTap: () => close(context, null),
              ),
          ],
        );
      },
    );
  }
}

class _CategorySection extends ConsumerWidget {
  const _CategorySection();

  // Aligned with the shared marketplace catalog categories so tapping a chip
  // filters the vendor list to real results.
  static const List<_CategoryItemData> _categories = [
    _CategoryItemData('Halls', Icons.domain_rounded),
    _CategoryItemData('Catering', Icons.restaurant_rounded),
    _CategoryItemData('Photography', Icons.photo_camera_rounded),
    _CategoryItemData('Makeup', Icons.face_retouching_natural_rounded),
    _CategoryItemData('Music', Icons.music_note_rounded),
    _CategoryItemData('Decor', Icons.local_florist_rounded),
    _CategoryItemData('Bakery', Icons.cake_rounded),
    _CategoryItemData('Planning', Icons.event_note_rounded),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: context.tr('home.browse_categories'),
          trailing: context.tr('home.view_all'),
          onTrailingTap: () => _openCategoryPicker(context, ref),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 18),
            itemBuilder: (context, index) {
              final category = _categories[index];
              return _CategoryItem(category: category);
            },
          ),
        ),
      ],
    );
  }

  void _openCategoryPicker(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        final selected = ref.read(selectedCategoryProvider);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'All categories',
                  style: AppTextStyles.headlineMd(color: AppColors.eventBlack)
                      .copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final category in _categories)
                      ChoiceChip(
                        avatar: Icon(
                          category.icon,
                          size: 18,
                          color: selected == category.label ? AppColors.onPrimary : AppColors.eventPrimary,
                        ),
                        label: Text(_categoryLabel(sheetContext, category.label)),
                        selected: selected == category.label,
                        selectedColor: AppColors.eventPrimary,
                        labelStyle: AppTextStyles.labelMd(
                          color: selected == category.label ? AppColors.onPrimary : AppColors.eventBlack,
                        ),
                        backgroundColor: AppColors.eventMutedBackground,
                        side: BorderSide.none,
                        onSelected: (_) {
                          ref.read(selectedCategoryProvider.notifier).state = category.label;
                          Navigator.of(sheetContext).pop();
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing, this.trailingIcon, this.onTrailingTap});

  final String title;
  final String? trailing;
  final IconData? trailingIcon;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTextStyles.headlineMd(
              color: AppColors.eventBlack,
            ).copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
          ),
        ),
        if (trailing != null)
          _SectionTrailing(text: trailing!, icon: trailingIcon, onTap: onTrailingTap),
      ],
    );
  }
}

class _SectionTrailing extends StatelessWidget {
  const _SectionTrailing({required this.text, this.icon, this.onTap});

  final String text;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, color: AppColors.eventAccent, size: 16),
          const SizedBox(width: 4),
        ],
        Text(
          text,
          style: AppTextStyles.labelMd(
            color: AppColors.eventAccent,
          ).copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
        ),
      ],
    );

    final content = icon == null
        ? child
        : Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.eventMutedBackground,
              borderRadius: BorderRadius.circular(AppRadius.full),
              border: Border.all(color: AppColors.eventBorder),
            ),
            child: child,
          );

    if (onTap == null) return content;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.full),
      onTap: onTap,
      child: Padding(
        padding: icon == null ? const EdgeInsets.symmetric(horizontal: 6, vertical: 6) : EdgeInsets.zero,
        child: content,
      ),
    );
  }
}

class _CategoryItemData {
  const _CategoryItemData(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _CategoryItem extends ConsumerWidget {
  const _CategoryItem({required this.category});

  final _CategoryItemData category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedCategoryProvider) == category.label;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: () {
        final notifier = ref.read(selectedCategoryProvider.notifier);
        notifier.state = selected ? null : category.label;
      },
      child: SizedBox(
        width: 68,
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: selected ? AppColors.eventPrimary : AppColors.eventMutedBackground,
                shape: BoxShape.circle,
              ),
              child: Icon(
                category.icon,
                color: selected ? AppColors.onPrimary : AppColors.eventPrimary,
                size: 27,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _categoryLabel(context, category.label),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSm(
                color: selected ? AppColors.eventPrimary : AppColors.eventDarkIcon,
              ).copyWith(fontWeight: FontWeight.w700, letterSpacing: 0),
            ),
          ],
        ),
      ),
    );
  }
}

String _categoryLabel(BuildContext context, String label) {
  return switch (label) {
    'Halls' => context.tr('home.halls'),
    'Makeup' => context.tr('home.makeup'),
    'Hair' => context.tr('home.hair'),
    'Catering' => context.tr('home.catering'),
    _ => label,
  };
}

class _VendorSection extends ConsumerStatefulWidget {
  const _VendorSection();

  static const String _location = 'New York, NY';
  static const int _pageLimit = 10;

  @override
  ConsumerState<_VendorSection> createState() => _VendorSectionState();
}

class _VendorSectionState extends ConsumerState<_VendorSection> {
  final List<MarketplaceVendor> _vendors = [];
  String? _loadedCurrencyCode;
  var _page = 1;
  var _hasNextPage = false;
  var _isLoading = true;
  var _isLoadingMore = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadVendors(refresh: true);
  }

  Future<void> _loadVendors({required bool refresh}) async {
    final currencyCode = ref.read(currencyProvider);
    final nextPage = refresh ? 1 : _page + 1;

    setState(() {
      if (refresh) {
        _isLoading = true;
        _errorMessage = null;
      } else {
        _isLoadingMore = true;
      }
    });

    try {
      final result = await ref
          .read(vendorApiServiceProvider)
          .getVendors(
            page: nextPage,
            limit: _VendorSection._pageLimit,
            location: _VendorSection._location,
            currencyCode: currencyCode,
          );

      if (!mounted) return;

      setState(() {
        if (refresh) {
          _vendors
            ..clear()
            ..addAll(result.vendors);
        } else {
          _vendors.addAll(result.vendors);
        }
        _page = result.page;
        _hasNextPage = result.hasNextPage;
        _loadedCurrencyCode = currencyCode;
        _isLoading = false;
        _isLoadingMore = false;
        _errorMessage = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
        _errorMessage = error.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyCode = ref.watch(currencyProvider);
    if (_loadedCurrencyCode != null && _loadedCurrencyCode != currencyCode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadVendors(refresh: true);
      });
    }

    final selectedCategory = ref.watch(selectedCategoryProvider);
    final visible = selectedCategory == null
        ? _vendors
        : _vendors.where((v) => v.category == selectedCategory).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeader(
          title: selectedCategory ?? context.tr('home.nearby_vendors'),
          trailing: context.tr('home.location'),
          trailingIcon: Icons.location_on_rounded,
        ),
        if (selectedCategory != null) ...[
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: ActionChip(
              avatar: const Icon(Icons.close_rounded, size: 16, color: AppColors.eventPrimary),
              label: Text('Clear filter', style: AppTextStyles.labelSm(color: AppColors.eventPrimary)),
              backgroundColor: AppColors.eventMutedBackground,
              side: BorderSide.none,
              onPressed: () => ref.read(selectedCategoryProvider.notifier).state = null,
            ),
          ),
        ],
        const SizedBox(height: 16),
        if (_isLoading)
          const Column(
            children: [
              VendorCardSkeleton(),
              SizedBox(height: 18),
              VendorCardSkeleton(),
              SizedBox(height: 18),
              VendorCardSkeleton(),
            ],
          )
        else if (_errorMessage != null && _vendors.isEmpty)
          _VendorStatusCard.error(
            context,
            message: _errorMessage!,
            onRetry: () => _loadVendors(refresh: true),
          )
        else if (_vendors.isEmpty)
          _VendorStatusCard.empty(
            context,
            onRetry: () => _loadVendors(refresh: true),
          )
        else if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'No vendors in this category yet.',
                style: AppTextStyles.bodyMd(color: AppColors.eventMutedForeground),
              ),
            ),
          )
        else ...[
          for (var index = 0; index < visible.length; index++) ...[
            _VendorCard(vendor: visible[index]),
            if (index != visible.length - 1) const SizedBox(height: 18),
          ],
          if (_errorMessage != null) ...[
            const SizedBox(height: 12),
            _InlineVendorError(
              message: _errorMessage!,
              onRetry: () => _loadVendors(refresh: false),
            ),
          ],
          if (_hasNextPage) ...[
            const SizedBox(height: 16),
            _LoadMoreVendorsButton(
              isLoading: _isLoadingMore,
              onPressed: _isLoadingMore
                  ? null
                  : () => _loadVendors(refresh: false),
            ),
          ],
        ],
      ],
    );
  }
}

String _formatVendorPrice(BuildContext context, MarketplaceVendor vendor) {
  if (vendor.priceAmount != null &&
      vendor.priceCurrency != null &&
      vendor.priceCurrency!.trim().isNotEmpty) {
    return formatMoney(
      Money(amount: vendor.priceAmount!, currencyCode: vendor.priceCurrency!),
      context,
    );
  }

  return vendor.priceLevel.isEmpty ? '' : vendor.priceLevel;
}

class _VendorCard extends StatelessWidget {
  const _VendorCard({required this.vendor});

  final MarketplaceVendor vendor;

  Future<void> _launch(BuildContext context, Uri uri, String failureMessage) async {
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failureMessage)));
    }
  }

  void _call(BuildContext context) {
    final phone = vendor.phone.replaceAll(RegExp(r'[^0-9+]'), '');
    if (phone.isEmpty) return;
    _launch(context, Uri(scheme: 'tel', path: phone), 'Could not start a call.');
  }

  void _whatsApp(BuildContext context) {
    final number = vendor.whatsapp.replaceAll(RegExp(r'[^0-9]'), '');
    if (number.isEmpty) return;
    _launch(context, Uri.parse('https://wa.me/$number'), 'Could not open WhatsApp.');
  }

  @override
  Widget build(BuildContext context) {
    final rating = vendor.rating == null
        ? '-'
        : vendor.rating!.toStringAsFixed(1);
    final price = _formatVendorPrice(context, vendor);
    final description = vendor.description.isEmpty
        ? 'Event vendor available for planning and bookings.'
        : vendor.description;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => VendorDetailScreen(vendor: vendor)),
      ),
      child: Container(
      decoration: BoxDecoration(
        color: AppColors.eventBackground,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: const [
          BoxShadow(
            color: AppColors.eventShadow,
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.lg),
                ),
                child: AspectRatio(
                  aspectRatio: 1.72,
                  child: _VendorPhoto(imageUrl: vendor.imageUrl),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: _RatingBadge(rating: rating),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: FavoriteOverlayButton(vendor: vendor),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        vendor.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            AppTextStyles.headlineMd(
                              color: AppColors.eventBlack,
                            ).copyWith(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0,
                            ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      price,
                      style: AppTextStyles.labelMd(
                        color: AppColors.eventAccent,
                      ).copyWith(fontWeight: FontWeight.w900, letterSpacing: 0),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelMd(
                    color: AppColors.eventMutedForeground,
                  ).copyWith(fontWeight: FontWeight.w500, letterSpacing: 0),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _VendorActionButton(
                        label: context.tr('home.call'),
                        icon: const Icon(Icons.phone_rounded, size: 19),
                        filled: true,
                        onPressed: vendor.phone.isEmpty ? null : () => _call(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _VendorActionButton(
                        label: context.tr('common.whatsapp'),
                        icon: const _WhatsAppGlyph(),
                        filled: false,
                        onPressed: vendor.whatsapp.isEmpty ? null : () => _whatsApp(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _VendorPhoto extends StatelessWidget {
  const _VendorPhoto({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    if (imageUrl.isEmpty) {
      return const _VendorPhotoPlaceholder();
    }

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      alignment: Alignment.center,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return const _VendorPhotoPlaceholder(isLoading: true);
      },
      errorBuilder: (context, error, stackTrace) {
        return const _VendorPhotoPlaceholder();
      },
    );
  }
}

class _VendorPhotoPlaceholder extends StatelessWidget {
  const _VendorPhotoPlaceholder({this.isLoading = false});

  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.eventMutedBackground,
      child: Center(
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.eventPrimary,
                ),
              )
            : const Icon(
                Icons.storefront_rounded,
                color: AppColors.eventMutedForeground,
                size: 40,
              ),
      ),
    );
  }
}

class _VendorStatusCard extends StatelessWidget {
  const _VendorStatusCard._({
    required this.title,
    required this.message,
    this.isLoading = false,
    this.onRetry,
  });

  _VendorStatusCard.error(
    BuildContext context, {
    required String message,
    required VoidCallback onRetry,
  }) : this._(
         title: context.tr('home.could_not_load_vendors'),
         message: message,
         onRetry: onRetry,
       );

  _VendorStatusCard.empty(BuildContext context, {required VoidCallback onRetry})
    : this._(
        title: context.tr('home.no_vendors_found'),
        message: context.tr('home.no_vendors_subtitle'),
        onRetry: onRetry,
      );

  final String title;
  final String message;
  final bool isLoading;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.eventBackground,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.eventBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (isLoading)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.eventPrimary,
                  ),
                )
              else
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.eventAccent,
                  size: 22,
                ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.labelMd(
                    color: AppColors.eventBlack,
                  ).copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: AppTextStyles.labelMd(
              color: AppColors.eventMutedForeground,
            ).copyWith(fontWeight: FontWeight.w500, letterSpacing: 0),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: Text(context.tr('common.retry')),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.eventAccent,
                padding: EdgeInsets.zero,
                textStyle: AppTextStyles.labelMd(
                  color: AppColors.eventAccent,
                ).copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _InlineVendorError extends StatelessWidget {
  const _InlineVendorError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            message,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelSm(
              color: AppColors.eventMutedForeground,
            ).copyWith(letterSpacing: 0),
          ),
        ),
        TextButton(onPressed: onRetry, child: Text(context.tr('common.retry'))),
      ],
    );
  }
}

class _LoadMoreVendorsButton extends StatelessWidget {
  const _LoadMoreVendorsButton({
    required this.isLoading,
    required this.onPressed,
  });

  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.eventAccent,
          side: const BorderSide(color: AppColors.eventAccent, width: 1.4),
          shape: const StadiumBorder(),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.eventAccent,
                ),
              )
            : Text(
                'Load more vendors',
                style: AppTextStyles.labelMd(
                  color: AppColors.eventAccent,
                ).copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
              ),
      ),
    );
  }
}

class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.rating});

  final String rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.eventBackground,
        borderRadius: BorderRadius.circular(AppRadius.full),
        boxShadow: const [
          BoxShadow(
            color: AppColors.eventShadow,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            color: AppColors.googleYellow,
            size: 17,
          ),
          const SizedBox(width: 3),
          Text(
            rating,
            style: AppTextStyles.labelMd(
              color: AppColors.eventBlack,
            ).copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
          ),
        ],
      ),
    );
  }
}

class _VendorActionButton extends StatelessWidget {
  const _VendorActionButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onPressed,
  });

  final String label;
  final Widget icon;
  final bool filled;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final foreground = filled ? AppColors.onPrimary : AppColors.eventAccent;
    return SizedBox(
      height: 44,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: IconTheme(
          data: IconThemeData(color: foreground),
          child: icon,
        ),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        style: OutlinedButton.styleFrom(
          backgroundColor: filled
              ? AppColors.eventPrimary
              : AppColors.eventBackground,
          foregroundColor: foreground,
          side: BorderSide(
            color: filled ? AppColors.eventPrimary : AppColors.eventAccent,
            width: 1.4,
          ),
          shape: const StadiumBorder(),
          textStyle: AppTextStyles.labelMd(
            color: foreground,
          ).copyWith(fontWeight: FontWeight.w800, letterSpacing: 0),
        ),
      ),
    );
  }
}

class _WhatsAppGlyph extends StatelessWidget {
  const _WhatsAppGlyph();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 21,
      height: 21,
      child: Stack(
        alignment: Alignment.center,
        children: const [
          Icon(Icons.chat_bubble_outline_rounded, size: 21),
          Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.phone_rounded, size: 11),
          ),
        ],
      ),
    );
  }
}

class _EventFlowBottomNav extends ConsumerWidget {
  const _EventFlowBottomNav();

  static const List<_BottomNavItemData> _items = [
    _BottomNavItemData('nav.home', Icons.home_rounded, true),
    _BottomNavItemData('nav.chat', Icons.chat_bubble_rounded, false),
    _BottomNavItemData('nav.checklist', Icons.fact_check_rounded, false),
    _BottomNavItemData('nav.profile', Icons.person_rounded, false),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeEvent = ref.watch(activeEventProvider);

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
      decoration: const BoxDecoration(
        color: AppColors.eventBackground,
        border: Border(top: BorderSide(color: AppColors.eventBorder)),
        boxShadow: [
          BoxShadow(
            color: AppColors.eventShadow,
            blurRadius: 18,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: _items.map((item) {
            return _BottomNavItem(
              item: item,
              onTap: item.label == 'nav.chat'
                  ? () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const ChatScreen()),
                      );
                    }
                  : item.label == 'nav.checklist'
                  ? () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChecklistScreen(
                            eventName:
                                activeEvent?.eventName ?? 'Evergreen Events',
                          ),
                        ),
                      );
                    }
                  : item.label == 'nav.profile'
                  ? () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ProfileScreen(),
                        ),
                      );
                    }
                  : null,
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _BottomNavItemData {
  const _BottomNavItemData(this.label, this.icon, this.active);

  final String label;
  final IconData icon;
  final bool active;
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({required this.item, this.onTap});

  final _BottomNavItemData item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final itemColor = item.active
        ? AppColors.eventPrimary
        : AppColors.eventMutedForeground;
    final iconColor = item.active
        ? AppColors.onPrimary
        : AppColors.eventMutedForeground;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: SizedBox(
        width: 78,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: item.active ? 48 : 40,
              height: 32,
              decoration: BoxDecoration(
                color: item.active
                    ? AppColors.eventPrimary
                    : AppColors.eventBackground,
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Icon(item.icon, color: iconColor, size: 23),
            ),
            const SizedBox(height: 4),
            Text(
              context.tr(item.label),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSm(color: itemColor).copyWith(
                fontWeight: item.active ? FontWeight.w800 : FontWeight.w600,
                letterSpacing: 0,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
