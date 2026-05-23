import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme.dart';
import '../../services/storage_service.dart';
import '../../services/notification_service.dart';
import '../../data/providers/app_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late bool _notificationsEnabled;
  late bool _adhanEnabled;
  late bool _morningAdhkarEnabled;
  late bool _eveningAdhkarEnabled;
  late bool _fridayKahfEnabled;
  late bool _lastThirdEnabled;
  late bool _preAdhanReminder;
  late bool _postPrayerReminder;
  late bool _duhaReminder;
  late bool _hourlyDhikr;
  late String _calculationMethod;
  late String _madhab;

  @override
  void initState() {
    super.initState();
    _notificationsEnabled = StorageService.notificationsEnabled;
    _adhanEnabled = StorageService.adhanEnabled;
    _morningAdhkarEnabled = StorageService.getBool('morningAdhkar', true);
    _eveningAdhkarEnabled = StorageService.getBool('eveningAdhkar', true);
    _fridayKahfEnabled = StorageService.getBool('fridayKahf', true);
    _lastThirdEnabled = StorageService.getBool('lastThird', true);
    _preAdhanReminder = StorageService.getBool('preAdhan', true);
    _postPrayerReminder = StorageService.getBool('postPrayer', true);
    _duhaReminder = StorageService.getBool('duhaReminder', true);
    _hourlyDhikr = StorageService.getBool('hourlyDhikr', false);
    _calculationMethod = StorageService.calculationMethod;
    _madhab = StorageService.madhab;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
          title: const Text('الإعدادات'),
          centerTitle: true,
          leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.pop(context))),
      body: ListView(
          padding: const EdgeInsets.all(16),
          physics: const BouncingScrollPhysics(),
          children: [
            _section('المظهر', Icons.palette_rounded),
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                tileColor: theme.colorScheme.surface,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                leading: Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    color: AppColors.primary,
                    size: 24),
                title: Text(isDark ? 'الوضع الداكن' : 'الوضع الفاتح',
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 15)),
                subtitle: const Text('اضغط للتبديل بين المظهر الفاتح والداكن',
                    style: TextStyle(fontSize: 12)),
                trailing: Switch.adaptive(
                  value: isDark,
                  onChanged: (val) => context.read<AppProvider>().toggleTheme(),
                  activeTrackColor: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 24),
            _section('الإشعارات والتنبيهات', Icons.notifications_rounded),
            _switchTile('تنبيه دخول وقت الصلاة', 'إشعار فوري عند كل أذان',
                Icons.notifications_active_rounded, _notificationsEnabled, (v) {
              setState(() => _notificationsEnabled = v);
              StorageService.setNotificationsEnabled(v);
            }),
            _switchTile('صوت الأذان', 'تشغيل صوت الأذان مع الإشعار',
                Icons.volume_up_rounded, _adhanEnabled, (v) {
              setState(() => _adhanEnabled = v);
              StorageService.setAdhanEnabled(v);
            }),

            _switchTile(
                'تذكير قبل الأذان بـ 15 دقيقة',
                'استعد للصلاة قبل دخول الوقت',
                Icons.timer_rounded,
                _preAdhanReminder, (v) {
              setState(() => _preAdhanReminder = v);
              StorageService.setBool('preAdhan', v);
            }),
            _switchTile(
                'تذكير بعد الأذان بـ 20 دقيقة',
                'هل صليت؟ لا تؤخر صلاتك',
                Icons.alarm_rounded,
                _postPrayerReminder, (v) {
              setState(() => _postPrayerReminder = v);
              StorageService.setBool('postPrayer', v);
            }),
            _switchTile('تذكير صلاة الضحى', 'تذكير يومي بصلاة الضحى',
                Icons.wb_sunny_rounded, _duhaReminder, (v) {
              setState(() => _duhaReminder = v);
              StorageService.setBool('duhaReminder', v);
            }),
            _switchTile('أذكار الصباح', 'تذكير بأذكار الصباح بعد الفجر',
                Icons.wb_twilight_rounded, _morningAdhkarEnabled, (v) {
              setState(() => _morningAdhkarEnabled = v);
              StorageService.setBool('morningAdhkar', v);
            }),
            _switchTile('أذكار المساء', 'تذكير بأذكار المساء قبل المغرب',
                Icons.nights_stay_rounded, _eveningAdhkarEnabled, (v) {
              setState(() => _eveningAdhkarEnabled = v);
              StorageService.setBool('eveningAdhkar', v);
            }),
            _switchTile('سورة الكهف يوم الجمعة', 'تذكير أسبوعي بقراءة الكهف',
                Icons.menu_book_rounded, _fridayKahfEnabled, (v) {
              setState(() => _fridayKahfEnabled = v);
              StorageService.setBool('fridayKahf', v);
            }),
            _switchTile('قيام الليل', 'تذكير بالثلث الأخير من الليل',
                Icons.bedtime_rounded, _lastThirdEnabled, (v) {
              setState(() => _lastThirdEnabled = v);
              StorageService.setBool('lastThird', v);
            }),
            _switchTile('ذكر كل ساعة', 'تذكير بذكر الله كل ساعة أثناء النهار',
                Icons.repeat_rounded, _hourlyDhikr, (v) {
              setState(() => _hourlyDhikr = v);
              StorageService.setBool('hourlyDhikr', v);
            }),
            const SizedBox(height: 24),
            _section('حساب مواقيت الصلاة', Icons.calculate_rounded),
            _buildDropdownTile('طريقة الحساب', 'اختر الطريقة المناسبة لمنطقتك',
                Icons.calculate_rounded, _calculationMethod, {
              'auto': 'تلقائي (حسب الموقع)',
              'egyptian': 'الهيئة المصرية',
              'umm_al_qura': 'أم القرى',
              'mwl': 'رابطة العالم الإسلامي',
              'isna': 'أمريكا الشمالية (ISNA)',
              'karachi': 'جامعة كراتشي',
              'turkey': 'ديانت التركية'
            }, (v) {
              setState(() => _calculationMethod = v);
              StorageService.setCalculationMethod(v);
            }),
            _buildDropdownTile(
                'المذهب',
                'يؤثر على وقت صلاة العصر',
                Icons.book_rounded,
                _madhab,
                {'shafi': 'الشافعي (الجمهور)', 'hanafi': 'الحنفي'}, (v) {
              setState(() => _madhab = v);
              StorageService.setMadhab(v);
            }),
            const SizedBox(height: 24),
            _section('المؤذن', Icons.mosque_rounded),
            _actionTile('اختيار المؤذن', 'اختر صوت المؤذن المفضل لديك',
                Icons.mosque_rounded, AppColors.primary, () {
              Navigator.pushNamed(context, '/muezzin');
            }),
            const SizedBox(height: 24),
            _section('عام', Icons.info_outline_rounded),
            _actionTile('مسح جميع الإشعارات', 'إلغاء جميع الإشعارات المجدولة',
                Icons.notifications_off_rounded, AppColors.error, () async {
              final scaffoldMessenger = ScaffoldMessenger.of(context);
              await NotificationService.cancelAllNotifications();
              if (mounted) {
                scaffoldMessenger.showSnackBar(SnackBar(
                    content: const Text('تم مسح جميع الإشعارات'),
                    backgroundColor: AppColors.primary,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12))));
              }
            }),
            const SizedBox(height: 40),
            Center(
                child: Column(children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: theme.dividerColor)),
                child: Column(children: [
                  const Icon(Icons.auto_stories_rounded,
                      color: AppColors.primary, size: 32),
                  const SizedBox(height: 8),
                  const Text('Muslim Guide v3.0.0',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text('© ${DateTime.now().year} Muslim Guide',
                      style: TextStyle(fontSize: 11, color: theme.hintColor)),
                ]),
              ),
            ])),
            const SizedBox(height: 40),
          ]),
    );
  }

  Widget _section(String title, IconData icon) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(title,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.primary))
      ]));

  Widget _switchTile(String title, String subtitle, IconData icon, bool value,
      ValueChanged<bool> onChanged) {
    return Container(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            tileColor: Theme.of(context).colorScheme.surface,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: Icon(icon, color: AppColors.primary, size: 24),
            title: Text(title,
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
            trailing: Switch.adaptive(
                value: value,
                onChanged: onChanged,
                activeTrackColor: AppColors.primary)));
  }

  Widget _actionTile(String title, String subtitle, IconData icon, Color color,
      VoidCallback onTap) {
    return Container(
        margin: const EdgeInsets.only(bottom: 8),
        child: ListTile(
            onTap: onTap,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            tileColor: Theme.of(context).colorScheme.surface,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: Icon(icon, color: color, size: 24),
            title: Text(title,
                style:
                    const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
            trailing: const Icon(Icons.chevron_left_rounded)));
  }

  Widget _buildDropdownTile(
      String title,
      String subtitle,
      IconData icon,
      String value,
      Map<String, String> options,
      ValueChanged<String> onChanged) {
    final theme = Theme.of(context);
    return Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: AppColors.primary, size: 24),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15)),
              Text(subtitle, style: const TextStyle(fontSize: 12))
            ])
          ]),
          const SizedBox(height: 12),
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                  color: theme.inputDecorationTheme.fillColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.dividerColor)),
              child: DropdownButton<String>(
                  value: value,
                  isExpanded: true,
                  underline: const SizedBox.shrink(),
                  dropdownColor: theme.colorScheme.surface,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded),
                  items: options.entries
                      .map((e) => DropdownMenuItem(
                          value: e.key,
                          child: Text(e.value,
                              style: const TextStyle(fontSize: 14))))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) onChanged(v);
                  })),
        ]));
  }
}
