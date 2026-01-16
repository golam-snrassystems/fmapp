# Fix SLF4J issue from Pusher
-keep class org.slf4j.** { *; }
-dontwarn org.slf4j.**

# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Flutter Downloader
-keep class vn.hunghd.flutterdownloader.** { *; }

# Flutter InAppWebView
-keep class com.pichillilorenzo.flutter_inappwebview.** { *; }

# Flutter Local Notifications
-keep class com.dexterous.flutterlocalnotifications.** { *; }

# Geolocator
-keep class com.baseflow.geolocator.** { *; }

# Google Maps
-keep class io.flutter.plugins.googlemaps.** { *; }

# R8/Proguard rules for Flutter Deferred Components (Play Core)
# These suppress missing class errors if you are not using dynamic features.
-dontwarn com.google.android.play.core.splitcompat.**
-dontwarn com.google.android.play.core.splitinstall.**
-dontwarn com.google.android.play.core.tasks.**
-dontwarn io.flutter.embedding.engine.deferredcomponents.**
