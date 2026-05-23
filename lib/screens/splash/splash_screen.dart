import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import '../../app/theme.dart';
import '../../app/routes.dart';
import '../../services/storage_service.dart';
import '../../services/prayer_service.dart';
import '../../data/providers/app_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );
    _startSplash();
  }

  Future<void> _startSplash() async {
    final provider = context.read<AppProvider>();
    await Future.delayed(const Duration(milliseconds: 300));
    _controller.forward();

    await provider.loadSavedLocation();

    if (provider.latitude == null || provider.longitude == null) {
      try {
        bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (serviceEnabled) {
          LocationPermission permission = await Geolocator.checkPermission();
          if (permission == LocationPermission.always ||
              permission == LocationPermission.whileInUse) {
            final position = await Geolocator.getCurrentPosition(
              locationSettings:
                  const LocationSettings(accuracy: LocationAccuracy.high),
            ).timeout(const Duration(seconds: 8));
            await provider.updateLocation(
                lat: position.latitude, lng: position.longitude);
          }
        }
      } catch (_) {}
    }

    if (provider.latitude != null && provider.longitude != null) {
      try {
        await PrayerService.scheduleAllPrayerNotifications()
            .timeout(const Duration(seconds: 10));
      } catch (_) {}
    }

    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    if (StorageService.hasSeenOnboarding) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.home);
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.5,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.12),
                    AppColors.secondary.withValues(alpha: 0.04),
                    Theme.of(context).scaffoldBackgroundColor,
                  ],
                  stops: const [0.0, 0.4, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            top: -120,
            left: -120,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ).animate(controller: _controller).scale(
              begin: const Offset(0.3, 0.3),
              duration: 2000.ms,
              curve: Curves.easeOut),
          Positioned(
            bottom: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.secondary.withValues(alpha: 0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ).animate(controller: _controller).scale(
              begin: const Offset(0.3, 0.3),
              delay: 300.ms,
              duration: 2000.ms,
              curve: Curves.easeOut),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(40),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.primary.withValues(alpha: 0.2),
                        AppColors.primary.withValues(alpha: 0.08),
                      ],
                    ),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        blurRadius: 60,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.primary.withValues(alpha: 0.15),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.auto_stories_rounded,
                        size: 64,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                )
                    .animate(controller: _controller)
                    .scale(
                      begin: const Offset(0.2, 0.2),
                      end: const Offset(1, 1),
                      duration: 900.ms,
                      curve: Curves.elasticOut,
                    )
                    .fadeIn(duration: 500.ms),
                const SizedBox(height: 36),
                ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [
                      Colors.white,
                      AppColors.primaryLight,
                      Colors.white,
                    ],
                  ).createShader(bounds),
                  child: const Text(
                    'إسلامي',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0,
                      height: 1.2,
                    ),
                  ),
                )
                    .animate(controller: _controller)
                    .fadeIn(delay: 400.ms, duration: 600.ms)
                    .slideY(begin: 0.3, end: 0),
                const SizedBox(height: 10),
                Text(
                  'رفيقك الروحي',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.textSecondary.withValues(alpha: 0.8),
                    letterSpacing: 0,
                    fontWeight: FontWeight.w300,
                  ),
                )
                    .animate(controller: _controller)
                    .fadeIn(delay: 700.ms, duration: 600.ms)
                    .slideY(begin: 0.3, end: 0),
                const SizedBox(height: 12),
                Container(
                  width: 60,
                  height: 2,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Colors.transparent,
                        AppColors.primary,
                        Colors.transparent
                      ],
                    ),
                    borderRadius: BorderRadius.circular(1),
                  ),
                )
                    .animate(controller: _controller)
                    .fadeIn(delay: 900.ms, duration: 500.ms)
                    .scaleX(begin: 0, end: 1),
                const SizedBox(height: 64),
                SizedBox(
                  width: 32,
                  height: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primary.withValues(alpha: 0.5),
                    ),
                  ),
                )
                    .animate(controller: _controller)
                    .fadeIn(delay: 1000.ms, duration: 500.ms),
              ],
            ),
          ),
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Text(
                  'Muslim Guide v3.0',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted.withValues(alpha: 0.5),
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'صُنع بحب لوجه الله',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted.withValues(alpha: 0.3),
                    letterSpacing: 0,
                  ),
                ),
              ],
            )
                .animate(controller: _controller)
                .fadeIn(delay: 1200.ms, duration: 600.ms),
          ),
        ],
      ),
    );
  }
}
