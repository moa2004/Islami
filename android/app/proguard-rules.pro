# Flutter specific ProGuard rules
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.plugin.** { *; }
-dontwarn io.flutter.embedding.**

# Firebase
-keep class com.google.firebase.** { *; }

# Geolocator
-keep class com.baseflow.geolocator.** { *; }

# Keep audio service
-keep class com.ryanheise.** { *; }

# Keep notification related
-keep class com.dexterous.** { *; }
