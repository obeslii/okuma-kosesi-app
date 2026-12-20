import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Google Play hedef API 36 istiyor (31 Ağustos 2026'dan beri). Gerçek değer CI'da paketten doğrulanır.
val playHedefApi = 36

// Play otomatik koruma için alt sınır 24 (_standart §5 madde 10).
val enAzSdk = maxOf(24, flutter.minSdkVersion)

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.kapimacerasi.okuma_kosesi"
    compileSdk = playHedefApi
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Paket adı kalıcıdır; iOS Bundle ID ile aynı (alt çizgi Apple'da geçersiz).
        applicationId = "com.kapimacerasi.okumakosesi"
        minSdk = enAzSdk
        targetSdk = playHedefApi
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // key.properties yoksa debug imzasına düşer: CI'da "derleniyor mu" için yeterli,
            // ama o paket Play'e YÜKLENEMEZ.
            signingConfig = if (keystorePropertiesFile.exists())
                signingConfigs.getByName("release") else signingConfigs.getByName("debug")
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
