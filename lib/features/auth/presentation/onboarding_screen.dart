import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:wanderly/core/theme/stitch_theme.dart';
import 'package:wanderly/shared/widgets/wanderly_button.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  static const _slides = [
    _SlideData(
      icon: Icons.explore_rounded,
      gradient: [Color(0xFF00C853), Color(0xFF00E676)],
      title: 'Discover Hidden Gems',
      body:
          'Explore curated places loved by locals — from secret cafés to breathtaking viewpoints.',
    ),
    _SlideData(
      icon: Icons.forum_rounded,
      gradient: [Color(0xFF00B0FF), Color(0xFF80D8FF)],
      title: 'Share Your Story',
      body:
          'Leave reviews, post photos, and connect with fellow travelers around the world.',
    ),
    _SlideData(
      icon: Icons.navigation_rounded,
      gradient: [Color(0xFFFF9100), Color(0xFFFFD180)],
      title: 'Your Journey Awaits',
      body:
          'Let AI guide your next adventure — personalized recommendations, just for you.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final isLast = _currentPage == _slides.length - 1;

    return Scaffold(
      backgroundColor: cs.surface,
      body: Stack(
        children: [
          // ── Premium background decorative glows ──
          Positioned(
            top: -150,
            left: -150,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              width: 380,
              height: 380,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _slides[_currentPage].gradient[0].withOpacity(0.06),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            right: -100,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _slides[_currentPage].gradient[1].withOpacity(0.04),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Skip button row
                Padding(
                  padding: const EdgeInsets.only(right: WanderlySpacing.md, top: WanderlySpacing.xs),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: AnimatedOpacity(
                      opacity: isLast ? 0 : 1,
                      duration: const Duration(milliseconds: 200),
                      child: TextButton(
                        onPressed: isLast ? null : () => context.go('/login'),
                        style: TextButton.styleFrom(
                          foregroundColor: cs.onSurfaceVariant.withOpacity(0.7),
                        ),
                        child: const Text(
                          'Skip',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
                ),

                // Page view
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _slides.length,
                    onPageChanged: (i) => setState(() => _currentPage = i),
                    itemBuilder: (context, index) {
                      return _SlidePage(slide: _slides[index]);
                    },
                  ),
                ),

                // Bottom controls
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    WanderlySpacing.xxxl,
                    WanderlySpacing.xxl,
                    WanderlySpacing.xxxl,
                    WanderlySpacing.xxxl,
                  ),
                  child: Column(
                    children: [
                      SmoothPageIndicator(
                        controller: _pageController,
                        count: _slides.length,
                        effect: ExpandingDotsEffect(
                          dotColor: cs.surfaceContainerHighest,
                          activeDotColor: _slides[_currentPage].gradient[0],
                          dotHeight: 8,
                          dotWidth: 8,
                          expansionFactor: 3.5,
                          spacing: 8,
                        ),
                      ),
                      const SizedBox(height: WanderlySpacing.xxxl),
                      WanderlyButton(
                        label: isLast ? 'Get Started' : 'Next',
                        onPressed: _nextPage,
                      ),
                      const SizedBox(height: WanderlySpacing.lg),
                      TextButton(
                        onPressed: () => context.go('/login'),
                        child: RichText(
                          text: TextSpan(
                            text: 'Already have an account? ',
                            style: tt.bodyMedium?.copyWith(
                                color: cs.onSurfaceVariant),
                            children: [
                              TextSpan(
                                text: 'Log in',
                                style: tt.bodyMedium?.copyWith(
                                  color: cs.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SlidePage extends StatelessWidget {
  const _SlidePage({required this.slide});
  final _SlideData slide;

  @override
  Widget build(BuildContext context) {
    final tt = Theme.of(context).textTheme;
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: WanderlySpacing.xxxl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _SlideIllustration(
            icon: slide.icon,
            gradientColors: slide.gradient,
          ),
          const SizedBox(height: WanderlySpacing.huge),
          Text(
            slide.title,
            style: tt.headlineMedium?.copyWith(
              color: cs.onSurface,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.8,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: WanderlySpacing.md),
          Text(
            slide.body,
            style: tt.bodyLarge?.copyWith(
              color: cs.onSurfaceVariant,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _SlideIllustration extends StatelessWidget {
  const _SlideIllustration({
    required this.icon,
    required this.gradientColors,
  });

  final IconData icon;
  final List<Color> gradientColors;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 250,
      height: 250,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 250,
            height: 250,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: gradientColors[1].withOpacity(0.08),
            ),
          ),
          Container(
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: gradientColors[1].withOpacity(0.12),
            ),
          ),
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: gradientColors[0].withOpacity(0.4),
                  blurRadius: 28,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(icon, size: 56, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _SlideData {
  const _SlideData({
    required this.icon,
    required this.gradient,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final List<Color> gradient;
  final String title;
  final String body;
}
