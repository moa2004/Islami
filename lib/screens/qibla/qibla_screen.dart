import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../data/providers/app_provider.dart';
import '../../services/prayer_service.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  double? _qiblaDirection;
  double _heading = 0;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadQibla();
    _listenCompass();
  }

  Future<void> _loadQibla() async {
    try {
      final provider = context.read<AppProvider>();
      if (provider.latitude != null && provider.longitude != null) {
        final direction = await PrayerService.getQiblaDirection(
          lat: provider.latitude!,
          lng: provider.longitude!,
        );
        setState(() {
          _qiblaDirection = direction;
          _isLoading = false;
        });
      } else {
        final direction = await PrayerService.getQiblaDirection();
        setState(() {
          _qiblaDirection = direction;
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'تعذر تحديد اتجاه القبلة. تأكد من تفعيل الموقع.';
        _isLoading = false;
      });
    }
  }

  void _listenCompass() {
    FlutterCompass.events?.listen((event) {
      if (mounted && event.heading != null) {
        setState(() => _heading = event.heading!);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('اتجاه القبلة'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator(color: AppColors.primary)
            : _error != null
                ? _buildError()
                : _buildCompass(),
      ),
    );
  }

  Widget _buildError() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.location_off_rounded, size: 64, color: AppColors.textMuted),
        const SizedBox(height: 16),
        Text(_error!, style: TextStyle(color: AppColors.textMuted, fontSize: 16), textAlign: TextAlign.center),
        const SizedBox(height: 24),
        ElevatedButton(onPressed: _loadQibla, child: const Text('إعادة المحاولة')),
      ],
    );
  }

  Widget _buildCompass() {
    final needleRotation = (_qiblaDirection ?? 0) - _heading;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          '🕋',
          style: TextStyle(fontSize: 48),
        ).animate().fadeIn(duration: 600.ms).scale(begin: const Offset(0.5, 0.5)),
        const SizedBox(height: 24),
        SizedBox(
          width: 280,
          height: 280,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Theme.of(context).cardColor, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      blurRadius: 40,
                      spreadRadius: 10,
                    ),
                  ],
                ),
              ),
              Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Theme.of(context).dividerColor, width: 1),
                ),
              ),
              Positioned(top: 12, child: Text('N', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w700, fontSize: 16))),
              Positioned(bottom: 12, child: Text('S', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w700, fontSize: 16))),
              Positioned(left: 12, child: Text('W', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w700, fontSize: 16))),
              Positioned(right: 12, child: Text('E', style: TextStyle(color: AppColors.textMuted, fontWeight: FontWeight.w700, fontSize: 16))),
              Transform.rotate(
                angle: needleRotation * pi / 180,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 4,
                      height: 90,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.2)],
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Container(
                      width: 4,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppColors.textMuted.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.5),
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ).animate().fadeIn(duration: 800.ms).scale(begin: const Offset(0.8, 0.8)),
        const SizedBox(height: 32),
        Text(
          '${_qiblaDirection?.round() ?? 0}°',
          style: const TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'اتجاه القبلة من موقعك',
          style: TextStyle(fontSize: 16, color: AppColors.textMuted),
        ),
      ],
    );
  }
}
