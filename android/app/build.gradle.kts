plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.boszi_collector"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = "11"
    }

    defaultConfig {
        applicationId = "com.example.boszi_collector"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")

            // ✅ CRITICAL FIX: prevent R8/Proguard from breaking Brother JNI fields
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

dependencies {
    implementation(files("libs/BrotherPrintLibrary.aar"))
}

// ✅ Kotlin DSL exclude
configurations.configureEach {
    exclude(group = "com.github.johnvuko", module = "BrotherPrintLibrary")
}

flutter {
    source = "../.."
}
