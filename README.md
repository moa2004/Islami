# Islami App

A comprehensive and modern Islamic application built with Flutter.

## Overview
Islami App is a fully featured mobile application designed to assist users in their daily religious practices. It provides a clean, user-friendly, and responsive interface to access essential Islamic resources and tools.

## Key Features
* Holy Quran: Read the complete Holy Quran with a comfortable page-turning experience, ability to save the last read position, and bookmark favorite surahs.
* Prayer Times & Adhan: Accurate prayer times calculation based on location and preferred calculation method, with reliable scheduled notifications for Adhan.
* Adhkar (Remembrances): A wide collection of daily Adhkar, including morning and evening supplications, accompanied by a counter tracker.
* Qibla Compass: An accurate Qibla direction finder to assist users in finding the correct direction for prayer from anywhere in the world.
* Islamic Radio & Reciters: Access to a variety of Islamic radio stations and high-quality audio recitations by renowned reciters.
* Hijri Calendar: View current dates in the Hijri calendar and daily Islamic events.
* Islamic Knowledge & Library: Sections dedicated to Tafsir, Hadith, Fiqh, Seerah (Prophet's Biography), and an interactive Islamic quiz.

## Technical Details
* Framework: Flutter (Dart)
* Architecture: Provider for state management, modular component design.
* Storage: SharedPreferences for local caching of user settings, bookmarks, and statistics.
* Notifications: flutter_local_notifications combined with android_alarm_manager_plus and flutter_timezone for exact alarm scheduling.

## Getting Started
To run this project locally:

1. Ensure you have the Flutter SDK installed on your machine.
2. Clone this repository.
3. Run `flutter pub get` to fetch all necessary dependencies.
4. Run `flutter run` to launch the application on a connected device or emulator.
