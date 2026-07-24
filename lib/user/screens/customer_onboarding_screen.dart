import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_theme.dart';

/// Shown once, right after a customer completes registration and before the
/// app opens — three "how to use the app" pages with a hero image, a short
/// explanation and feature highlights. Each advances with Next; the last
/// enters the app.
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
    required this.title,
    required this.body,
    required this.features,
  });

  final String imageUrl;
  final IconData icon;
  final String title;
  final String body;
  final List<_Feature> features;
}

const _pages = [
  _OnboardPage(
    imageUrl: 'https://images.unsplash.com/photo-1519167758481-83f550bb49b3?auto=format&fit=crop&w=1200&q=80',
    icon: Icons.search_rounded,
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

  void _enterApp() => Navigator.of(context).pushReplacementNamed('/home');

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
      body: SafeArea(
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
                itemBuilder: (context, i) => _OnboardPageView(page: _pages[i]),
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
                      _Dots(count: _pages.length, index: _index),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _next,
                          child: Text(_isLast ? 'Get Started' : 'Next'),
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
    );
  }
}

class _OnboardPageView extends StatelessWidget {
  const _OnboardPageView({required this.page});

  final _OnboardPage page;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeroImage(imageUrl: page.imageUrl, icon: page.icon),
              const SizedBox(height: 28),
              Text(page.title, style: AppTextStyles.headlineLg()),
              const SizedBox(height: 10),
              Text(
                page.body,
                style: AppTextStyles.bodyLg(color: AppColors.onSurfaceVariant).copyWith(height: 1.5),
              ),
              const SizedBox(height: 22),
              for (final feature in page.features) ...[
                _FeatureRow(feature: feature),
                if (feature != page.features.last) const SizedBox(height: 14),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroImage extends StatelessWidget {
  const _HeroImage({required this.imageUrl, required this.icon});

  final String imageUrl;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: AspectRatio(
        aspectRatio: 5 / 3,
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return _Fallback(icon: icon, shimmer: true);
          },
          errorBuilder: (_, _, _) => _Fallback(icon: icon),
        ),
      ),
    );
  }
}

/// Branded gradient placeholder shown while the photo loads or if it fails.
class _Fallback extends StatelessWidget {
  const _Fallback({required this.icon, this.shimmer = false});

  final IconData icon;
  final bool shimmer;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryContainer],
        ),
      ),
      child: Center(
        child: Icon(icon, color: AppColors.onPrimary.withValues(alpha: shimmer ? 0.5 : 0.85), size: 56),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.feature});

  final _Feature feature;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primaryContainer.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Icon(feature.icon, color: AppColors.primary, size: 21),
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
  const _Dots({required this.count, required this.index});

  final int count;
  final int index;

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
              color: i == index ? AppColors.primary : AppColors.outlineVariant,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
          ),
      ],
    );
  }
}
