plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.wetry"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973" // ✅ force latest NDK

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11

        // Enable core library desugaring (required by some plugins)
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.wetry"
        minSdk = 23
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

// Add the desugaring runtime library so AGP can desugar newer Java APIs used by plugins
dependencies {
    // Kotlin DSL: use add(...) with the configuration name and the dependency string
    add("coreLibraryDesugaring", "com.android.tools:desugar_jdk_libs:2.0.3")
}

flutter {
    source = "../.."
}
