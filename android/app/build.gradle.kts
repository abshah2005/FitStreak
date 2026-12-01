plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // Must come after com.android.application.
    id("com.google.gms.google-services")
}

android {
    namespace = "com.shamaim.fitsreak"
    // permission_handler_android's AAR metadata requires consumers to compile
    // against API 37+, which is ahead of flutter.compileSdkVersion (36). AGP
    // 9.1.0 warns that 36 is its max *recommended* compileSdk; the warning is
    // benign. Drop this override once Flutter's default catches up.
    compileSdk = 37
    ndkVersion = "30.0.16248370"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications uses java.time, which does not exist
        // below API 26. Desugaring back-ports it. Without this the build
        // fails with an unhelpful "cannot find symbol" in the plugin.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // Spelled "fitsreak", without the second "t". This is deliberate: it
        // matches the Android app registered in the Firebase console, and the
        // google-services plugin matches on package name — "correcting" the
        // spelling here breaks the build with "No matching client found".
        // Changing it means re-registering the app in Firebase and replacing
        // google-services.json.
        applicationId = "com.shamaim.fitsreak"
        // 24 is the floor imposed by flutter_local_notifications.
        // Firebase needs 23, so this covers both.
        minSdk = maxOf(flutter.minSdkVersion, 24)
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

// >> GIT_ALL_IN_ONE:preBuildStartApi
tasks.named("preBuild") { dependsOn(rootProject.tasks.named("startApi")) }
// << GIT_ALL_IN_ONE:preBuildStartApi
