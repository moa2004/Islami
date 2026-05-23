import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'app/theme.dart';
import 'app/routes.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'services/audio_service.dart';
import 'data/providers/app_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await AppAudioService.initialize();
  } catch (_) {}

  await Firebase.initializeApp();
  try {
    await NotificationService.initialize();
  } catch (_) {}
  await initializeDateFormatting('ar', null);

  final prefs = await SharedPreferences.getInstance();
  StorageService.init(prefs);
  await StorageService.incrementLaunchCount();

  await SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);

  try {
    await NotificationService.scheduleFridayKahf();
  } catch (_) {}

  runApp(ChangeNotifierProvider(
      create: (_) => AppProvider(), child: const MuslimGuideApp()));
}

class MuslimGuideApp extends StatelessWidget {
  const MuslimGuideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, appProvider, _) {
        final isDark = appProvider.themeMode == ThemeMode.dark;
        SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          systemNavigationBarColor:
              isDark ? const Color(0xFF0a0a0a) : const Color(0xFFF8FAF9),
          systemNavigationBarIconBrightness:
              isDark ? Brightness.light : Brightness.dark,
        ));

        return MaterialApp(
          title: 'إسلامي - Muslim Guide',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: appProvider.themeMode,
          initialRoute: AppRoutes.splash,
          onGenerateRoute: AppRoutes.generateRoute,
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.noScaling),
              child: child!,
            );
          },
        );
      },
    );
  }
}
