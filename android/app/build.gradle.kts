import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing key, from android/key.properties (gitignored, never
// committed: the repo is public). Format:
//   storeFile=/home/<you>/basic-bible-upload.jks
//   storePassword=...
//   keyAlias=upload
//   keyPassword=...
// Without the file, release builds fall back to the debug key so the project
// still builds on other machines and in CI; such builds can't update an
// install signed with the release key.
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use(::load)
}
val hasReleaseKey = keystoreProperties.getProperty("storeFile") != null

android {
    namespace = "ca.joshuamc.basic_bible"
    // flutter_local_notifications 23 needs compileSdk 37 (Flutter's default
    // is still 36). Compile SDK only: it changes no runtime behaviour.
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Required by flutter_local_notifications (download notifications, #55).
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "ca.joshuamc.basic_bible"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        // Google Play Product Requirement (enforced from February 15, 2027):
        // apps with over 10 MB of DEX code must reach 25% obfuscation,
        // optimization and shrinking. R8 does all three. Flutter's Gradle
        // plugin already turns it on for release; it is set here too so a
        // Flutter or AGP change can't quietly turn it off. Play reads the
        // figures from BUNDLE-METADATA/com.android.tools/r8.json in the .aab.
        getByName("release") {
            isMinifyEnabled = true
            isShrinkResources = true
        }
        // Profile (phone test builds) is signed like release, so the two can
        // replace each other on a device without uninstalling (a key change
        // would wipe on-device notes) and shared links verify for both.
        matching { it.name == "release" || it.name == "profile" }.configureEach {
            signingConfig = signingConfigs.getByName(
                if (hasReleaseKey) "release" else "debug",
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    // flutter_local_notifications relies on desugaring (see its README).
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // Recommended alongside desugaring to avoid a Flutter crash on Android 12L+
    // (flutter/flutter#110658).
    implementation("androidx.window:window:1.0.0")
    implementation("androidx.window:window-java:1.0.0")
}
