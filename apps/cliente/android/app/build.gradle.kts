import java.util.Base64

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// The values of `--dart-define-from-file=config/<flavor>.json`, which Flutter
// hands to Gradle as `dart-defines` (each `NAME=value` in base64). Only the
// key of the real map is read here (spec 004, ADR-0028); it never lives in
// the repository.
val dartDefines: Map<String, String> =
    (project.findProperty("dart-defines") as String?)
        ?.split(",")
        ?.mapNotNull { encoded ->
            val pair = String(Base64.getDecoder().decode(encoded), Charsets.UTF_8)
                .split("=", limit = 2)
            if (pair.size == 2) pair[0] to pair[1] else null
        }
        ?.toMap()
        ?: emptyMap()

android {
    namespace = "br.com.horelia.cliente"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Provisional until the domain is confirmed (CLAUDE.md, section 16).
        applicationId = "br.com.horelia.cliente"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // The key of the real map of Descobrir (US-030), restricted in Google
        // Cloud to these packages and signing keys. Empty without the key in
        // the config: the app then hides the map (Q11) and never starts it.
        manifestPlaceholders["googleMapsAndroidKey"] =
            dartDefines["GOOGLE_MAPS_ANDROID_KEY"].orEmpty().trim()

        // End-to-end tests with Patrol (ADR-0026): each test runs in its own
        // process with the app data cleared, as if just installed.
        testInstrumentationRunner = "pl.leancode.patrol.PatrolJUnitRunner"
        testInstrumentationRunnerArguments["clearPackageData"] = "true"
    }

    testOptions {
        execution = "ANDROIDX_TEST_ORCHESTRATOR"
    }

    // One app per environment, side by side on the same phone (ADR-0020).
    // Run with: flutter run --flavor dev -t lib/main_dev.dart \
    //   --dart-define-from-file=config/dev.json
    flavorDimensions += "environment"
    productFlavors {
        create("dev") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            manifestPlaceholders["appName"] = "Horélia Dev"
        }
        create("stg") {
            dimension = "environment"
            applicationIdSuffix = ".stg"
            versionNameSuffix = "-stg"
            manifestPlaceholders["appName"] = "Horélia Stg"
        }
        create("prod") {
            dimension = "environment"
            manifestPlaceholders["appName"] = "Horélia"
        }
    }

    buildTypes {
        release {
            // The store signing comes with the release pipeline (Sprint 0,
            // block 9). Until then, debug keys, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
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
    // Runs each Patrol test in a fresh process (see testOptions above).
    androidTestUtil("androidx.test:orchestrator:1.5.1")
}
