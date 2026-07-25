pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    // Pinned below AGP 9 deliberately: AGP 9's "built-in Kotlin" migration is
    // still incompatible with this app's plugin set (file_picker requires it
    // enabled to compile its own Kotlin sources, but flutter_plugin_android_lifecycle
    // gets Flutter's legacy classic-KGP auto-apply forced onto it either way,
    // which AGP 9 hard-rejects when built-in Kotlin is enabled — an upstream
    // Flutter bug fixed in commit 5c55b772c55, not yet on the stable channel).
    id("com.android.application") version "8.13.2" apply false
    id("org.jetbrains.kotlin.android") version "2.3.20" apply false
}

include(":app")
