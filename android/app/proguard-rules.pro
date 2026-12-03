# Flutter
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }
-dontwarn io.flutter.embedding.**

# Plugins used by 成篇
-keep class com.llfbandit.record.** { *; }
-keep class com.it_nomads.fluttersecurestorage.** { *; }
-keep class androidx.security.** { *; }
-keep class com.mr.flutter.plugin.fileutils.** { *; }
-keep class com.android.documentsui.** { *; }

# Keep JNI / Flutter JNI bindings
-keep class dev.flutter.plugins.** { *; }
-keep class io.github.flutter.** { *; }

-dontwarn org.apache.tika.**
-dontwarn javax.annotation.**
-dontwarn org.slf4j.**
