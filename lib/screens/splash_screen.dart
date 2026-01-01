import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:permission_handler/permission_handler.dart';
import 'webview_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _showPermissionDialog = false;
  int _permissionStep = 0;

  final List<Map<String, dynamic>> _permissions = [
    {
      'permission': Permission.notification,
      'title': 'الإشعارات',
      'description': 'للتنبيه بمواقيت الصلاة والأذان',
      'icon': Icons.notifications_outlined,
    },
    {
      'permission': Permission.location,
      'title': 'الموقع',
      'description': 'لتحديد اتجاه القبلة ومواقيت الصلاة بدقة',
      'icon': Icons.location_on_outlined,
    },
  ];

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
    await Future.delayed(const Duration(milliseconds: 500));
    _controller.forward();
    await Future.delayed(const Duration(seconds: 2));

    final notificationStatus = await Permission.notification.status;
    final locationStatus = await Permission.location.status;

    if (notificationStatus.isDenied || locationStatus.isDenied) {
      if (mounted) {
        setState(() => _showPermissionDialog = true);
      }
    } else {
      _navigateToHome();
    }
  }

  Future<void> _requestCurrentPermission() async {
    if (_permissionStep >= _permissions.length) {
      _navigateToHome();
      return;
    }

    final permissionData = _permissions[_permissionStep];
    final permission = permissionData['permission'] as Permission;

    await permission.request();

    setState(() {
      _permissionStep++;
    });

    if (_permissionStep >= _permissions.length) {
      await Future.delayed(const Duration(milliseconds: 300));
      _navigateToHome();
    }
  }

  void _navigateToHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const WebViewScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF18181B),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.5,
                colors: [
                  const Color(0xFF10B981).withValues(alpha: 0.15),
                  const Color(0xFF18181B),
                ],
              ),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(35),
                    border: Border.all(
                      color: const Color(0xFF10B981).withValues(alpha: 0.3),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF10B981).withValues(alpha: 0.3),
                        blurRadius: 40,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.auto_stories,
                    size: 70,
                    color: Color(0xFF10B981),
                  ),
                )
                    .animate(controller: _controller)
                    .scale(
                      begin: const Offset(0.5, 0.5),
                      end: const Offset(1, 1),
                      duration: 800.ms,
                      curve: Curves.elasticOut,
                    )
                    .fadeIn(duration: 500.ms),
                const SizedBox(height: 30),
                const Text(
                  'إسلامي',
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2,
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
                    color: Colors.white.withValues(alpha: 0.7),
                    letterSpacing: 1,
                  ),
                )
                    .animate(controller: _controller)
                    .fadeIn(delay: 700.ms, duration: 600.ms)
                    .slideY(begin: 0.3, end: 0),
                const SizedBox(height: 60),
                if (!_showPermissionDialog)
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        const Color(0xFF10B981).withValues(alpha: 0.7),
                      ),
                    ),
                  )
                      .animate(controller: _controller)
                      .fadeIn(delay: 1000.ms, duration: 500.ms),
              ],
            ),
          ),
          if (_showPermissionDialog && _permissionStep < _permissions.length)
            _buildPermissionDialog(),
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Text(
              'Muslim Guide',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.4),
                letterSpacing: 2,
              ),
            )
                .animate(controller: _controller)
                .fadeIn(delay: 1200.ms, duration: 600.ms),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionDialog() {
    final permissionData = _permissions[_permissionStep];

    return Container(
      color: Colors.black.withValues(alpha: 0.7),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color(0xFF27272A),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFF10B981).withValues(alpha: 0.3),
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF10B981).withValues(alpha: 0.1),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  permissionData['icon'] as IconData,
                  size: 40,
                  color: const Color(0xFF10B981),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                permissionData['title'] as String,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                permissionData['description'] as String,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withValues(alpha: 0.7),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${_permissionStep + 1} من ${_permissions.length}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        setState(() => _permissionStep++);
                        if (_permissionStep >= _permissions.length) {
                          _navigateToHome();
                        }
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        'لاحقاً',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _requestCurrentPermission,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'السماح',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        )
            .animate()
            .scale(
              begin: const Offset(0.9, 0.9),
              duration: 300.ms,
              curve: Curves.easeOut,
            )
            .fadeIn(duration: 200.ms),
      ),
    );
  }
}
