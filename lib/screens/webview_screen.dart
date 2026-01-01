import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:vibration/vibration.dart';
import '../services/audio_service.dart';
import '../services/prayer_time_service.dart';
import '../services/notification_service.dart';
import 'fiqh_chat_screen.dart';
class WebViewScreen extends StatefulWidget {
  const WebViewScreen({super.key});
  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}
class _WebViewScreenState extends State<WebViewScreen>
    with WidgetsBindingObserver {
  late WebViewController _controller;
  bool _isLoading = true;
  bool _isOffline = false;
  double _progress = 0;
  static const String _baseUrl = 'https://muslim-guide-nine.vercel.app/ar';
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initWebView();
    _checkConnectivity();
    _scheduleNotifications();
  }
  Future<void> _scheduleNotifications() async {
    try {
      await PrayerTimeService.scheduleAllPrayerNotifications();
      await NotificationService.scheduleDailyAdhkar(
        id: 900,
        title: 'أذكار الصباح',
        body: 'ابدأ يومك بذكر الله ☀️',
        hour: 7,
        minute: 0,
      );
      await NotificationService.scheduleDailyAdhkar(
        id: 901,
        title: 'أذكار المساء',
        body: 'طبت وطاب مساؤك بذكر الله 🌙',
        hour: 17,
        minute: 0,
      );
    } catch (e) {
      debugPrint('Error scheduling notifications: $e');
    }
  }
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkConnectivity();
    }
  }
  Future<void> _checkConnectivity() async {
    final result = await Connectivity().checkConnectivity();
    setState(() {
      _isOffline = result.contains(ConnectivityResult.none) || result.isEmpty;
    });
  }
  void _initWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF18181B))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            setState(() {
              _progress = progress / 100;
              if (progress == 100) {
                _isLoading = false;
              }
            });
          },
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) async {
            setState(() {
              _isLoading = false;
            });
            await _controller.runJavaScript('''
              document.body.style.webkitTouchCallout = 'none';
              document.body.style.webkitUserSelect = 'none';
              document.documentElement.style.overflow = 'auto';
              document.documentElement.style.scrollbarWidth = 'none';
              document.body.style.paddingTop = 'env(safe-area-inset-top)';
              document.body.style.paddingBottom = 'env(safe-area-inset-bottom)';
            ''');
          },
          onNavigationRequest: (NavigationRequest request) {
            if (_isExternalLink(request.url)) {
              _launchExternalUrl(request.url);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
          onWebResourceError: (WebResourceError error) {
            if (error.errorCode == -2) {
              setState(() => _isOffline = true);
            }
          },
        ),
      )
      ..addJavaScriptChannel(
        'FlutterBridge',
        onMessageReceived: (JavaScriptMessage message) {
          _handleJavaScriptMessage(message.message);
        },
      )
      ..loadRequest(Uri.parse(_baseUrl));
  }
  bool _isExternalLink(String url) {
    return !url.contains('muslim-guide') &&
        (url.startsWith('http') ||
            url.startsWith('tel:') ||
            url.startsWith('mailto:') ||
            url.startsWith('whatsapp:'));
  }
  Future<void> _launchExternalUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
  void _handleJavaScriptMessage(String message) {
    if (message.startsWith('share:')) {
      final content = message.substring(6);
      Share.share(content);
    } else if (message == 'haptic') {
      HapticFeedback.lightImpact();
    } else if (message.startsWith('audio:')) {
      final audioUrl = message.substring(6);
      AppAudioService.play(audioUrl);
    }
  }
  Future<bool> _onWillPop() async {
    if (await _controller.canGoBack()) {
      _controller.goBack();
      if (await Vibration.hasVibrator() == true) {
        Vibration.vibrate(duration: 20);
      }
      return false;
    }
    if (!mounted) return false;
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            backgroundColor: const Color(0xFF27272A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text(
              'الخروج من التطبيق',
              style: TextStyle(color: Colors.white),
              textAlign: TextAlign.center,
            ),
            content: Text(
              'هل تريد الخروج من Muslim Guide؟',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text(
                  'لا',
                  style: TextStyle(color: Color(0xFF10B981)),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('نعم', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ) ??
        false;
  }
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF18181B),
        floatingActionButton: !_isOffline
            ? FloatingActionButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (context) => const FiqhChatScreen()),
                  );
                },
                backgroundColor: const Color(0xFF10B981),
                child:
                    const Icon(Icons.chat_bubble_outline, color: Colors.white),
              )
            : null,
        body: SafeArea(
          child: Stack(
            children: [
              if (!_isOffline)
                WebViewWidget(controller: _controller)
              else
                _buildOfflineWidget(),
              if (_isLoading && !_isOffline)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: Colors.transparent,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF10B981),
                    ),
                    minHeight: 3,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
  Widget _buildOfflineWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF27272A),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                Icons.wifi_off_rounded,
                size: 64,
                color: Colors.white.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'لا يوجد اتصال بالإنترنت',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'تحقق من اتصالك بالإنترنت وحاول مرة أخرى',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                setState(() => _isOffline = false);
                _controller.reload();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}