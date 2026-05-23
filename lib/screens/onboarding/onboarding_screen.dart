import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../app/theme.dart';
import '../../app/routes.dart';
import '../../services/notification_service.dart';
import '../../services/storage_service.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingData> _pages = [
    OnboardingData(
      title: 'مواقيت الصلاة',
      subtitle: 'مواقيت دقيقة حسب موقعك مع تنبيهات الأذان وصلاة الضحى.',
      icon: Icons.mosque_rounded,
      gradient: [const Color(0xFF059669), const Color(0xFF10B981)],
      bgGlow: const Color(0xFF10B981),
    ),
    OnboardingData(
      title: 'القرآن الكريم',
      subtitle: 'اقرأ واستمع للقرآن الكريم بأصوات أشهر القراء مع تفسير ميسر.',
      icon: Icons.menu_book_rounded,
      gradient: [const Color(0xFF7C3AED), const Color(0xFF8B5CF6)],
      bgGlow: const Color(0xFF8B5CF6),
    ),
    OnboardingData(
      title: 'العلم الشرعي',
      subtitle: 'منهج متكامل في العقيدة والفقه والسيرة وقصص الأنبياء.',
      icon: Icons.school_rounded,
      gradient: [const Color(0xFFD97706), const Color(0xFFF59E0B)],
      bgGlow: const Color(0xFFF59E0B),
    ),
    OnboardingData(
      title: 'الأذكار والتنبيهات',
      subtitle: 'أذكار الصباح والمساء وأدعية يومية مع تذكيرات ذكية.',
      icon: Icons.notifications_active_rounded,
      gradient: [const Color(0xFF0891B2), const Color(0xFF06B6D4)],
      bgGlow: const Color(0xFF06B6D4),
    ),
  ];

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  Future<void> _completeOnboarding() async {
    try {
      await NotificationService.requestPermissions();
    } catch (_) {}
    try {
      await Permission.location.request();
    } catch (_) {}
    await StorageService.setOnboardingSeen();
    if (mounted) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Stack(
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment.topCenter,
                    radius: 1.2,
                    colors: [
                      _pages[_currentPage].bgGlow.withValues(alpha: 0.15),
                      _pages[_currentPage].bgGlow.withValues(alpha: 0.05),
                      Theme.of(context).scaffoldBackgroundColor,
                    ],
                    stops: const [0.0, 0.4, 1.0],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SmoothPageIndicator(
                          controller: _pageController,
                          count: _pages.length,
                          effect: ExpandingDotsEffect(
                            activeDotColor: _pages[_currentPage].gradient[1],
                            dotColor: Theme.of(context).cardColor,
                            dotHeight: 8,
                            dotWidth: 8,
                            expansionFactor: 4,
                            spacing: 6,
                          ),
                        ),
                        if (_currentPage < _pages.length - 1)
                          TextButton(
                            onPressed: _completeOnboarding,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(
                                    color: AppColors.textMuted
                                        .withValues(alpha: 0.3)),
                              ),
                            ),
                            child: const Text(
                              'تخطي',
                              style: TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 15,
                              ),
                            ),
                          )
                        else
                          const SizedBox(width: 60),
                      ],
                    ),
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      onPageChanged: (index) =>
                          setState(() => _currentPage = index),
                      itemCount: _pages.length,
                      itemBuilder: (context, index) {
                        return _buildPage(_pages[index], index);
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
                    child: Column(
                      children: [
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '${_currentPage + 1} / ${_pages.length}',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textMuted.withValues(alpha: 0.6),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 60,
                          child: ElevatedButton(
                            onPressed: _nextPage,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _pages[_currentPage].gradient[1],
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              elevation: 0,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _currentPage < _pages.length - 1
                                      ? Icons.arrow_forward_ios_rounded
                                      : Icons.rocket_launch_rounded,
                                  size: 18,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _currentPage < _pages.length - 1
                                      ? 'التالي'
                                      : 'ابدأ رحلتك',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                            .animate(key: ValueKey('btn_$_currentPage'))
                            .fadeIn(duration: 300.ms)
                            .slideY(begin: 0.2, end: 0),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(OnboardingData data, int index) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      data.bgGlow.withValues(alpha: 0.15),
                      data.bgGlow.withValues(alpha: 0.05),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(40),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: data.gradient,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: data.gradient[0].withValues(alpha: 0.4),
                      blurRadius: 50,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Icon(
                  data.icon,
                  size: 80,
                  color: Colors.white,
                ),
              )
                  .animate(key: ValueKey('img_$index'))
                  .fadeIn(duration: 400.ms),
            ],
          ),
          const SizedBox(height: 48),
          Text(
            data.title,
            style: const TextStyle(
              fontSize: 34,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              height: 1.2,
              letterSpacing: 0,
            ),
            textAlign: TextAlign.center,
          )
              .animate(key: ValueKey('title_$index'))
              .fadeIn(delay: 200.ms, duration: 500.ms)
              .slideY(begin: 0.2, end: 0),
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 3,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: data.gradient),
              borderRadius: BorderRadius.circular(2),
            ),
          )
              .animate(key: ValueKey('line_$index'))
              .fadeIn(delay: 400.ms, duration: 400.ms)
              .scaleX(begin: 0, end: 1),
          const SizedBox(height: 20),
          Text(
            data.subtitle,
            style: TextStyle(
              fontSize: 17,
              color: AppColors.textSecondary.withValues(alpha: 0.9),
              height: 1.7,
            ),
            textAlign: TextAlign.center,
          )
              .animate(key: ValueKey('sub_$index'))
              .fadeIn(delay: 400.ms, duration: 500.ms)
              .slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }
}

class OnboardingData {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;
  final Color bgGlow;

  OnboardingData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.bgGlow,
  });
}
