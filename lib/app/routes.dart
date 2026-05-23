import 'package:flutter/material.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/quran/quran_screen.dart';
import '../screens/quran/surah_reader_screen.dart';
import '../screens/adhkar/adhkar_screen.dart';
import '../screens/adhkar/adhkar_category_screen.dart';
import '../screens/knowledge/knowledge_screen.dart';
import '../screens/knowledge/knowledge_detail_screen.dart';
import '../screens/qibla/qibla_screen.dart';
import '../screens/hadith/hadith_screen.dart';
import '../screens/radio/radio_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/settings/muezzin_screen.dart';
import '../screens/tafsir/tafsir_screen.dart';
import '../screens/knowledge/quiz_screen.dart';
import '../screens/knowledge/shaarawi_screen.dart';
import '../screens/knowledge/prophets_audio_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String quran = '/quran';
  static const String surahReader = '/surah-reader';
  static const String adhkar = '/adhkar';
  static const String adhkarCategory = '/adhkar-category';
  static const String knowledge = '/knowledge';
  static const String knowledgeDetail = '/knowledge-detail';
  static const String qibla = '/qibla';
  static const String hadith = '/hadith';
  static const String radio = '/radio';
  static const String quiz = '/quiz';
  static const String settings = '/settings';

  static const String tafsir = '/tafsir';
  static const String shaarawi = '/shaarawi';
  static const String prophetsAudio = '/prophets-audio';
  static const String muezzin = '/muezzin';

  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return _fadeRoute(const SplashScreen());
      case onboarding:
        return _fadeRoute(const OnboardingScreen());
      case home:
        return _fadeRoute(const HomeScreen());
      case quran:
        return _slideRoute(const QuranScreen());
      case surahReader:
        final args = routeSettings.arguments as Map<String, dynamic>;
        return _slideRoute(SurahReaderScreen(
          surahNumber: args['surahNumber'],
          surahName: args['surahName'],
        ));
      case adhkar:
        return _slideRoute(const AdhkarScreen());
      case adhkarCategory:
        final args = routeSettings.arguments as Map<String, dynamic>;
        return _slideRoute(AdhkarCategoryScreen(
          category: args['category'],
          title: args['title'],
        ));
      case knowledge:
        return _slideRoute(const KnowledgeScreen());
      case knowledgeDetail:
        final args = routeSettings.arguments as Map<String, dynamic>;
        return _slideRoute(KnowledgeDetailScreen(
          title: args['title'],
          category: args['category'],
        ));
      case qibla:
        return _slideRoute(const QiblaScreen());
      case hadith:
        return _slideRoute(const HadithScreen());
      case radio:
        return _slideRoute(const RadioScreen());
      case quiz:
        return _slideRoute(const QuizScreen());
      case settings:
        return _slideRoute(const SettingsScreen());
      case tafsir:
        return _slideRoute(const TafsirScreen());
      case shaarawi:
        return _slideRoute(const ShaarawiScreen());
      case prophetsAudio:
        return _slideRoute(const ProphetsAudioScreen());
      case muezzin:
        return _slideRoute(const MuezzinScreen());
      default:
        return _fadeRoute(const HomeScreen());
    }
  }

  static PageRouteBuilder _fadeRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 400),
    );
  }

  static PageRouteBuilder _slideRoute(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 0.05);
        const end = Offset.zero;
        final tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: Curves.easeOutCubic),
        );
        return SlideTransition(
          position: animation.drive(tween),
          child: FadeTransition(opacity: animation, child: child),
        );
      },
      transitionDuration: const Duration(milliseconds: 350),
    );
  }
}
