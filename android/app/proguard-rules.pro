# Flutter's own embedding classes are invoked via JNI/reflection from the engine.
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }
-dontwarn io.flutter.embedding.**

# GeneratedPluginRegistrant is generated at build time and referenced by name.
-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }

# Keep annotation-driven serialization entry points used by installed plugins
# (flutter_secure_storage's Android Keystore/EncryptedSharedPreferences bridge,
# image_picker/file_picker's native activity-result handlers).
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes InnerClasses

# Play Core split-install classes are referenced reflectively by the Flutter
# engine's deferred-components support even when this app doesn't use it.
-dontwarn com.google.android.play.core.**
