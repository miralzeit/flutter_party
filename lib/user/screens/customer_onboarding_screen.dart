import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';
import 'event_prompt_screen.dart';

/// Shown once, right after a customer completes registration and before the
/// app opens — three "how to use the app" pages, each with its own brand
/// accent, a hero image, a short explanation and feature highlights. The
/// backdrop tint shifts between pages, and each page's content fades and rises
/// in with a stagger. Each advances with Next; the last enters the app.
class CustomerOnboardingScreen extends StatefulWidget {
  const CustomerOnboardingScreen({super.key});

  @override
  State<CustomerOnboardingScreen> createState() => _CustomerOnboardingScreenState();
}

class _Feature {
  const _Feature(this.icon, this.text);
  final IconData icon;
  final String text;
}

class _OnboardPage {
  const _OnboardPage({
    required this.imageUrl,
    required this.icon,
    required this.accent,
    required this.title,
    required this.body,
    required this.features,
  });

  final String imageUrl;
  final IconData icon;
  final Color accent;
  final String title;
  final String body;
  final List<_Feature> features;
}

const _pages = [
  _OnboardPage(
    imageUrl: 'https://images.unsplash.com/photo-1519167758481-83f550bb49b3?auto=format&fit=crop&w=1200&q=80',
    icon: Icons.search_rounded,
    accent: AppColors.primary, // teal
    title: 'Discover top vendors',
    body: 'Explore halls, catering, photographers, makeup, music and décor — everything for your event in one place.',
    features: [
      _Feature(Icons.category_rounded, 'Browse and filter by category'),
      _Feature(Icons.star_rounded, 'Compare ratings, prices and photos'),
      _Feature(Icons.place_rounded, 'Find vendors near your event'),
    ],
  ),
  _OnboardPage(
    imageUrl: 'https://images.unsplash.com/photo-1506784983877-45594efa4cbe?auto=format&fit=crop&w=1200&q=80',
    icon: Icons.fact_check_outlined,
    accent: AppColors.secondary, // pink
    title: 'Plan every detail',
    body: 'Create your event and stay organized from the first idea all the way to the big day.',
    features: [
      _Feature(Icons.event_rounded, 'Set your event type, date and place'),
      _Feature(Icons.checklist_rounded, 'Build a checklist and track tasks'),
      _Feature(Icons.trending_up_rounded, 'Watch your progress as you go'),
    ],
  ),
  _OnboardPage(
    imageUrl: 'https://images.unsplash.com/photo-1530103862676-de8c9debad1d?auto=format&fit=crop&w=1200&q=80',
    icon: Icons.favorite_rounded,
    accent: AppColors.tertiary, // gold
    title: 'Save & connect instantly',
    body: 'Keep your favorites close and reach out to vendors the moment you find the right one.',
    features: [
      _Feature(Icons.favorite_border_rounded, 'Add vendors to your wishlist'),
      _Feature(Icons.call_rounded, 'Call or WhatsApp in one tap'),
      _Feature(Icons.card_giftcard_rounded, 'Create a registry to share'),
    ],
  ),
];

class _CustomerOnboardingScreenState extends State<CustomerOnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isLast => _index == _pages.length - 1;
  Color get _accent => _pages[_index].accent;

  // After the walkthrough (whether finished or skipped) ask whether the
  // customer already has an event to plan, before dropping them on Home.
  void _enterApp() => Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const EventPromptScreen()),
      );

  void _next() {
    if (_isLast) {
      _enterApp();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      // Backdrop tinted with the active page's accent, animating as pages change.
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.alphaBlend(_accent.withValues(alpha: 0.14), AppColors.background),
              AppColors.background,
            ],
            stops: const [0.0, 0.55],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 8, 12, 0),
                  child: TextButton(
                    onPressed: _enterApp,
                    child: Text('Skip', style: AppTextStyles.labelMd(color: AppColors.onSurfaceVariant)),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemCount: _pages.length,
                  itemBuilder: (context, i) => _OnboardPageView(
                    page: _pages[i],
                    active: i == _index,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _Dots(count: _pages.length, index: _index, accent: _accent),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _next,
                            // The button carries the current page's accent so
                            // the whole screen reads as one colour story.
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _accent,
                              foregroundColor: Colors.white,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(_isLast ? 'Get Started' : 'Next'),
                                const SizedBox(width: 8),
                                Icon(_isLast ? Icons.celebration_rounded : Icons.arrow_forward_rounded, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One onboarding page. Its content fades and rises in with a per-element
/// stagger whenever the page becomes [active] (including on first show).
class _OnboardPageView extends StatefulWidget {
  const _OnboardPageView({required this.page, required this.active});

  final _OnboardPage page;
  final bool active;

  @override
  State<_OnboardPageView> createState() => _OnboardPageViewState();
}

class _OnboardPageViewState extends State<_OnboardPageView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 750),
  );

  @override
  void initState() {
    super.initState();
    if (widget.active) _c.forward();
  }

  @override
  void didUpdateWidget(covariant _OnboardPageView old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) {
      _c.forward(from: 0);
    } else if (!widget.active && old.active) {
      _c.value = 0; // re-arm so it plays again next time it's shown
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Wraps [child] so it fades + slides up over an interval offset by [order],
  /// giving the page a staggered entrance.
  Widget _staggered(int order, Widget child) {
    final start = (order * 0.1).clamp(0.0, 0.5);
    final anim = CurvedAnimation(
      parent: _c,
      curve: Interval(start, (start + 0.5).clamp(0.0, 1.0), curve: Curves.easeOutCubic),
    );
    return AnimatedBuilder(
      animation: anim,
      builder: (context, _) => Opacity(
        opacity: anim.value,
        child: Transform.translate(offset: Offset(0, (1 - anim.value) * 26), child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.page;
    final features = page.features;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _staggered(0, _HeroImage(imageUrl: page.imageUrl, icon: page.icon, accent: page.accent)),
              const SizedBox(height: 30),
              _staggered(1, Text(page.title, style: AppTextStyles.headlineLg())),
              const SizedBox(height: 10),
              _staggered(
                2,
                Text(
                  page.body,
                  style: AppTextStyles.bodyLg(color: AppColors.onSurfaceVariant).copyWith(height: 1.5),
                ),
              ),
              const SizedBox(height: 22),
              for (var i = 0; i < features.length; i++) ...[
                _staggered(3 + i, _FeatureRow(feature: features[i], accent: page.accent)),
                if (i != features.length - 1) const SizedBox(height: 14),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroImage extends StatelessWidget {
  const _HeroImage({required this.imageUrl, required this.icon, required this.accent});

  final String imageUrl;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: AspectRatio(
        aspectRatio: 5 / 3,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              imageUrl,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return _Fallback(icon: icon, accent: accent, shimmer: true);
              },
              errorBuilder: (_, _, _) => _Fallback(icon: icon, accent: accent),
            ),
            // Accent scrim so the floating badge and image corners feel branded.
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    accent.withValues(alpha: 0.55),
                  ],
                  stops: const [0.5, 1.0],
                ),
              ),
            ),
            // Floating icon badge in the accent colour.
            Positioned(
              left: 16,
              bottom: 16,
              child: Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.45),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 26),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Branded gradient placeholder shown while the photo loads or if it fails.
class _Fallback extends StatelessWidget {
  const _Fallback({required this.icon, required this.accent, this.shimmer = false});

  final IconData icon;
  final Color accent;
  final bool shimmer;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [accent, Color.alphaBlend(Colors.black.withValues(alpha: 0.35), accent)],
        ),
      ),
      child: Center(
        child: Icon(icon, color: Colors.white.withValues(alpha: shimmer ? 0.5 : 0.85), size: 56),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.feature, required this.accent});

  final _Feature feature;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(feature.icon, color: accent, size: 21),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            feature.text,
            style: AppTextStyles.labelMd(color: AppColors.onSurface).copyWith(fontSize: 15),
          ),
        ),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.count, required this.index, required this.accent});

  final int count;
  final int index;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == index ? 22 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == index ? accent : AppColors.outlineVariant,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
      ],
    );
  }
}
