import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart' hide TextDirection;
import '../../app/theme.dart';
import '../../app/routes.dart';
import '../../data/providers/app_provider.dart';
import '../../services/prayer_service.dart';
import '../../services/storage_service.dart';
import '../quran/quran_screen.dart';
import '../adhkar/adhkar_screen.dart';
import '../radio/reciters_screen.dart';
import '../../widgets/mini_player.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _currentIndex = 0;
  Timer? _countdownTimer;
  String _countdown = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initLocation();
    _startCountdown();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<AppProvider>().loadPrayerTimes();
      _rescheduleIfNeeded();
    }
  }

  Future<void> _rescheduleIfNeeded() async {
    if (await PrayerService.needsRescheduling()) {
      await PrayerService.scheduleAllPrayerNotifications();
    }
  }

  void _startCountdown() {
    _updateCountdown();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) => _updateCountdown());
  }

  void _updateCountdown() {
    final provider = context.read<AppProvider>();
    final next = provider.nextPrayer;
    if (next != null) {
      final Duration remaining = next['remaining'] as Duration;
      if (remaining.isNegative) { provider.loadPrayerTimes(); return; }
      final h = remaining.inHours, m = remaining.inMinutes % 60, s = remaining.inSeconds % 60;
      if (mounted) {
        setState(() {
          _countdown = h > 0
              ? '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}'
              : '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
        });
      }
    }
  }

  Future<void> _initLocation() async {
    final provider = context.read<AppProvider>();
    if (provider.latitude != null) return;
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      ).timeout(const Duration(seconds: 10));
      await provider.updateLocation(lat: pos.latitude, lng: pos.longitude);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: IndexedStack(
        index: _currentIndex,
        children: [_buildHomePage(), _buildQuranPage(), _buildAdhkarPage(), _buildReadersPage(), _buildMorePage()],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          _buildBottomNav(),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(top: BorderSide(color: Theme.of(context).dividerColor, width: 0.5)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, -5))],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _navItem(0, Icons.home_rounded, 'الرئيسية'),
              _navItem(1, Icons.menu_book_rounded, 'القرآن'),
              _navItem(2, Icons.spa_rounded, 'الأذكار'),
              _navItem(3, Icons.mic_rounded, 'القراء'),
              _navItem(4, Icons.grid_view_rounded, 'المزيد'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.12) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.15 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: Icon(icon, color: isSelected ? AppColors.primary : AppColors.textMuted, size: 24),
            ),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 10, fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500, color: isSelected ? AppColors.primary : AppColors.textMuted)),
          ],
        ),
      ),
    );
  }

  Widget _buildHomePage() {
    return Consumer<AppProvider>(builder: (context, provider, _) {
      return RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: Theme.of(context).cardColor,
        onRefresh: () async { await provider.loadPrayerTimes(); await provider.loadHijriDate(); },
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: Column(children: [
                    _buildHeader(provider),
                    const SizedBox(height: 20),
                    _buildHijriCard(provider).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(height: 16),
                    _buildNextPrayerCard(provider).animate().fadeIn(delay: 100.ms, duration: 500.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(height: 16),
                    _buildPrayerTracker(provider).animate().fadeIn(delay: 150.ms, duration: 500.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(height: 16),
                    _buildPrayerTimesCard(provider).animate().fadeIn(delay: 200.ms, duration: 500.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(height: 16),
                    const SizedBox(height: 16),
                    _buildQuickAdhkar(provider, Theme.of(context)).animate().fadeIn(delay: 250.ms, duration: 500.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(height: 16),
                    _buildQuickActions().animate().fadeIn(delay: 300.ms, duration: 500.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(height: 16),
                    _buildDailyInspiration().animate().fadeIn(delay: 400.ms, duration: 500.ms).slideY(begin: 0.1, end: 0),
                    const SizedBox(height: 100),
                  ]),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildHeader(AppProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('السلام عليكم 👋', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Theme.of(context).textTheme.bodyLarge?.color)),
              const SizedBox(height: 4),
              const Text('نتمنى لك يوماً مليئاً بالبركة', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.location_on_outlined, size: 14, color: AppColors.textMuted),
                const SizedBox(width: 4),
                Text(provider.locationLabel, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
              ]),
            ],
          ),
        ),
        Row(children: [
          _headerButton(provider.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, AppColors.secondary, () => provider.toggleTheme()),
          const SizedBox(width: 8),
          _headerButton(Icons.settings_outlined, AppColors.textSecondary, () => Navigator.pushNamed(context, AppRoutes.settings)),
        ]),
      ],
    );
  }

  Widget _headerButton(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Icon(icon, size: 20, color: color),
      ),
    );
  }

  Widget _buildHijriCard(AppProvider provider) {
    final hijri = provider.hijriDate;
    final gregorianDate = DateFormat('EEEE، d MMMM yyyy', 'ar').format(DateTime.now());
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.primary.withValues(alpha: 0.15), AppColors.primary.withValues(alpha: 0.05)]),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Column(children: [
        if (provider.isLoadingHijri) const SizedBox(height: 60, child: Center(child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)))
        else hijri != null
            ? Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('${hijri['day']}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.primaryLight)),
                    const SizedBox(width: 6),
                    Text('${hijri['month']}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.primaryLight)),
                    const SizedBox(width: 6),
                    Text('${hijri['year']}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.primaryLight)),
                    const SizedBox(width: 6),
                    const Text('هـ', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.primaryLight)),
                  ],
                ),
              )
            : const Text('...', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.primaryLight), textAlign: TextAlign.center),
        const SizedBox(height: 6),
        Text(gregorianDate, style: const TextStyle(fontSize: 14, color: AppColors.textMuted), textAlign: TextAlign.center),
      ]),
    );
  }

  Widget _buildNextPrayerCard(AppProvider provider) {
    final next = provider.nextPrayer;
    if (next == null) return const SizedBox.shrink();
    final prayerName = next['name'] as String;
    final prayerTime = next['time'] as DateTime;
    final timeStr = DateFormat('hh:mm a', 'ar').format(prayerTime);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF059669), Color(0xFF10B981)]),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('الصلاة القادمة', style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.8))),
          const SizedBox(height: 2),
          Text(prayerName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
        ])),
        const SizedBox(width: 16),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(timeStr, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
            child: Text(_countdown, style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.95), fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])),
          ),
        ]),
        const SizedBox(width: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(18)),
          child: const Icon(Icons.mosque_rounded, color: Colors.white, size: 28),
        ),
      ]),
    );
  }

  Widget _buildPrayerTracker(AppProvider provider) {
    final prayers = provider.prayerTimes;
    if (prayers == null) return const SizedBox.shrink();
    final played = StorageService.playedPrayersToday;
    final prayerNames = ['الفجر', 'الظهر', 'العصر', 'المغرب', 'العشاء'];
    final now = DateTime.now();
    final completedCount = played.length;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(children: [
            Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: AppColors.accent.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.check_circle_rounded, size: 16, color: AppColors.accent)),
            const SizedBox(width: 10),
            const Text('متابعة الصلوات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          ]),
          Text('$completedCount/5', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: prayerNames.map((name) {
          final isPrayed = played.contains(name);
          final pTime = prayers[name];
          final isPast = pTime != null && pTime.isBefore(now);
          return GestureDetector(
            onTap: isPast ? () async { await StorageService.markPrayerPlayed(name); setState(() {}); } : null,
            child: Column(children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 44, height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isPrayed ? AppColors.primary.withValues(alpha: 0.15) : isPast ? Theme.of(context).cardColor : Theme.of(context).cardColor.withValues(alpha: 0.5),
                  border: Border.all(color: isPrayed ? AppColors.primary : isPast ? AppColors.textMuted.withValues(alpha: 0.3) : Colors.transparent, width: 2),
                ),
                child: Icon(isPrayed ? Icons.check_rounded : Icons.circle_outlined, size: 20, color: isPrayed ? AppColors.primary : isPast ? AppColors.textMuted : AppColors.textMuted.withValues(alpha: 0.3)),
              ),
              const SizedBox(height: 6),
              Text(name, style: TextStyle(fontSize: 11, color: isPrayed ? AppColors.primary : AppColors.textMuted, fontWeight: isPrayed ? FontWeight.w700 : FontWeight.w500)),
            ]),
          );
        }).toList()),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(value: completedCount / 5, backgroundColor: Theme.of(context).cardColor, color: AppColors.primary, minHeight: 4),
        ),
      ]),
    );
  }

  Widget _buildPrayerTimesCard(AppProvider provider) {
    final prayers = provider.prayerTimes;
    if (prayers == null) return Container(padding: const EdgeInsets.all(32), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(22), border: Border.all(color: Theme.of(context).dividerColor)), child: const Center(child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary)));
    final now = DateTime.now();
    bool nextFound = false;
    final prayerList = prayers.entries.where((e) => e.key != 'الشروق').map((e) { final isNext = !nextFound && e.value.isAfter(now); if (isNext) nextFound = true; return MapEntry(e.key, {'time': e.value, 'isNext': isNext}); }).toList();
    if (!nextFound && prayerList.isNotEmpty) { prayerList[0] = MapEntry(prayerList[0].key, {'time': prayerList[0].value['time']!, 'isNext': true}); }
    final icons = {'الفجر': Icons.dark_mode_outlined, 'الظهر': Icons.wb_sunny_outlined, 'العصر': Icons.wb_twilight_outlined, 'المغرب': Icons.nights_stay_outlined, 'العشاء': Icons.bedtime_outlined};
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(22), border: Border.all(color: Theme.of(context).dividerColor)),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('مواقيت الصلاة', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)), Icon(Icons.schedule_rounded, size: 20, color: AppColors.textMuted)]),
        const SizedBox(height: 16),
        ...prayerList.map((entry) {
          final name = entry.key; final time = entry.value['time'] as DateTime; final isNext = entry.value['isNext'] as bool;
          final timeStr = DateFormat('hh:mm a', 'ar').format(time);
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(color: isNext ? AppColors.primary.withValues(alpha: 0.1) : Colors.transparent, borderRadius: BorderRadius.circular(16), border: isNext ? Border.all(color: AppColors.primary.withValues(alpha: 0.3)) : null),
            child: Row(children: [
              Icon(icons[name] ?? Icons.access_time, size: 20, color: isNext ? AppColors.primary : AppColors.textMuted),
              const SizedBox(width: 12),
              Expanded(child: Text(name, style: TextStyle(fontSize: 16, fontWeight: isNext ? FontWeight.w700 : FontWeight.w500, color: isNext ? AppColors.primary : AppColors.textSecondary))),
              Text(timeStr, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: isNext ? AppColors.primary : AppColors.textPrimary, fontFeatures: const [FontFeature.tabularFigures()])),
            ]),
          );
        }),
      ]),
    );
  }

  Widget _buildQuickActions() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('الخدمات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 12),
      GridView.count(
        shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 4, childAspectRatio: 0.85, crossAxisSpacing: 12, mainAxisSpacing: 12,
        children: [
          _buildActionItem('القرآن', Icons.menu_book_rounded, const Color(0xFF10B981), () => setState(() => _currentIndex = 1)),
          _buildActionItem('الأذكار', Icons.spa_rounded, const Color(0xFF8B5CF6), () => setState(() => _currentIndex = 2)),
          _buildActionItem('القبلة', Icons.explore_rounded, const Color(0xFFF59E0B), () => Navigator.pushNamed(context, AppRoutes.qibla)),
          _buildActionItem('الحديث', Icons.format_quote_rounded, const Color(0xFF06B6D4), () => Navigator.pushNamed(context, AppRoutes.hadith)),
          _buildActionItem('العلم', Icons.school_rounded, const Color(0xFFEC4899), () => Navigator.pushNamed(context, AppRoutes.knowledge)),
          _buildActionItem('الراديو', Icons.radio_rounded, const Color(0xFFF97316), () => Navigator.pushNamed(context, AppRoutes.radio)),
          _buildActionItem('التفسير', Icons.auto_stories_rounded, const Color(0xFF6366F1), () => Navigator.pushNamed(context, AppRoutes.tafsir)),
          _buildActionItem('الاختبارات', Icons.quiz_rounded, const Color(0xFF14B8A6), () => Navigator.pushNamed(context, AppRoutes.quiz)),
        ],
      ),
    ]);
  }

  Widget _buildActionItem(String label, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(18), border: Border.all(color: Theme.of(context).dividerColor)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: color, size: 24)),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        ]),
      ),
    );
  }

  Widget _buildQuickAdhkar(AppProvider provider, ThemeData theme) {
    bool isMorning = true;
    final now = DateTime.now();
    if (provider.prayerTimes != null) {
      final asr = provider.prayerTimes!['العصر'];
      final fajr = provider.prayerTimes!['الفجر'];
      if (asr != null && fajr != null) {
        if (now.isAfter(asr) || now.isBefore(fajr)) {
          isMorning = false;
        }
      }
    } else {
      isMorning = now.hour >= 4 && now.hour < 15;
    }

    final adhkarList = isMorning ? [
      {'text': 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ', 'source': 'رواه أبو داود'},
      {'text': 'اللَّهُمَّ بِكَ أَصْبَحْنَا، وَبِكَ أَمْسَيْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ النُّشُورُ', 'source': 'رواه الترمذي'},
      {'text': 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا', 'source': 'رواه أبو داود'},
      {'text': 'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ، وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ', 'source': 'رواه الترمذي'},
    ] : [
      {'text': 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ', 'source': 'رواه أبو داود'},
      {'text': 'اللَّهُمَّ بِكَ أَمْسَيْنَا، وَبِكَ أَصْبَحْنَا، وَبِكَ نَحْيَا، وَبِكَ نَمُوتُ، وَإِلَيْكَ الْمَصِيرُ', 'source': 'رواه الترمذي'},
      {'text': 'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا', 'source': 'رواه أبو داود'},
      {'text': 'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ، أَصْلِحْ لِي شَأْنِي كُلَّهُ، وَلَا تَكِلْنِي إِلَى نَفْسِي طَرْفَةَ عَيْنٍ', 'source': 'رواه الترمذي'},
    ];
    final dhikr = adhkarList[DateTime.now().day % adhkarList.length];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(isMorning ? Icons.wb_sunny_rounded : Icons.nights_stay_rounded, color: isMorning ? Colors.orange : Colors.indigo, size: 20),
              const SizedBox(width: 8),
              Text(isMorning ? 'ورد الصباح' : 'ورد المساء', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.primary)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            dhikr['text']!,
            style: const TextStyle(fontSize: 16, height: 1.6, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            dhikr['source']!,
            style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyInspiration() {
    final quotes = [
      {'text': 'إِنَّ مَعَ الْعُسْرِ يُسْرًا', 'source': 'سورة الشرح'},
      {'text': 'وَلَا تَيْأَسُوا مِن رَّوْحِ اللَّهِ', 'source': 'سورة يوسف'},
      {'text': 'فَاذْكُرُونِي أَذْكُرْكُمْ', 'source': 'سورة البقرة'},
      {'text': 'وَمَن يَتَوَكَّلْ عَلَى اللَّهِ فَهُوَ حَسْبُهُ', 'source': 'سورة الطلاق'},
      {'text': 'وَقَالَ رَبُّكُمُ ادْعُونِي أَسْتَجِبْ لَكُمْ', 'source': 'سورة غافر'},
      {'text': 'وَاصْبِرْ وَمَا صَبْرُكَ إِلَّا بِاللَّهِ', 'source': 'سورة النحل'},
      {'text': 'لَا تَحْزَنْ إِنَّ اللَّهَ مَعَنَا', 'source': 'سورة التوبة'},
      {'text': 'وَهُوَ مَعَكُمْ أَيْنَ مَا كُنتُمْ', 'source': 'سورة الحديد'},
      {'text': 'سَيَجْعَلُ اللَّهُ بَعْدَ عُسْرٍ يُسْرًا', 'source': 'سورة الطلاق'},
    ];
    final quote = quotes[DateTime.now().day % quotes.length];
    return Container(
      width: double.infinity, padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AppColors.secondary.withValues(alpha: 0.12), AppColors.secondary.withValues(alpha: 0.04)]),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.15)),
      ),
      child: Column(children: [
        Icon(Icons.format_quote_rounded, color: AppColors.secondary.withValues(alpha: 0.5), size: 32),
        const SizedBox(height: 12),
        Text('« ${quote['text']} »', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.5, fontFamily: 'Amiri'), textAlign: TextAlign.center, textDirection: TextDirection.rtl),
        const SizedBox(height: 8),
        Text(quote['source']!, style: TextStyle(fontSize: 14, color: AppColors.secondary.withValues(alpha: 0.7)), textDirection: TextDirection.rtl),
      ]),
    );
  }

  Widget _buildQuranPage() => const QuranScreen();
  Widget _buildAdhkarPage() => const AdhkarScreen();
  Widget _buildReadersPage() => const RecitersScreen();

  Widget _buildMorePage() {
    final items = [
      _MI('القبلة', Icons.explore_rounded, () => Navigator.pushNamed(context, AppRoutes.qibla), const Color(0xFFF59E0B)),
      _MI('الحديث الشريف', Icons.format_quote_rounded, () => Navigator.pushNamed(context, AppRoutes.hadith), const Color(0xFF06B6D4)),
      _MI('العلم الشرعي', Icons.school_rounded, () => Navigator.pushNamed(context, AppRoutes.knowledge), const Color(0xFFEC4899)),
      _MI('التفسير', Icons.auto_stories_rounded, () => Navigator.pushNamed(context, AppRoutes.tafsir), const Color(0xFF6366F1)),
      _MI('تفسير الشعراوي', Icons.record_voice_over_rounded, () => Navigator.pushNamed(context, AppRoutes.shaarawi), const Color(0xFFD946EF)),
      _MI('قصص الأنبياء', Icons.history_edu_rounded, () => Navigator.pushNamed(context, AppRoutes.prophetsAudio), const Color(0xFFF97316)),
      _MI('الإذاعة', Icons.radio_rounded, () => Navigator.pushNamed(context, AppRoutes.radio), const Color(0xFF8B5CF6)),
      _MI('اختبر معلوماتك', Icons.quiz_rounded, () => Navigator.pushNamed(context, AppRoutes.quiz), const Color(0xFF10B981)),
      _MI('الإعدادات', Icons.settings_rounded, () => Navigator.pushNamed(context, AppRoutes.settings), AppColors.textMuted),
    ];
    return SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('المزيد', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
      const SizedBox(height: 20),
      ...items.map((item) => Padding(padding: const EdgeInsets.only(bottom: 10), child: ListTile(
        onTap: item.onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        tileColor: Theme.of(context).cardColor,
        leading: Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: item.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)), child: Icon(item.icon, color: item.color, size: 22)),
        title: Text(item.label, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.textMuted),
      ))),
    ]));
  }
}

class _MI { final String label; final IconData icon; final VoidCallback onTap; final Color color; _MI(this.label, this.icon, this.onTap, this.color); }
