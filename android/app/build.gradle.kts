// ============================================================
// build.gradle.kts - Configuração Android para Flutter Sensores Demo
// Disciplina: Programação para Dispositivos Móveis II
// ============================================================
// CONCEITO ARQUITETURAL: Este arquivo configura a camada nativa Android.
// Os plugins Flutter (câmera, GPS, sensores) compilam código Kotlin/Java
// aqui, que é exposto ao Dart via Platform Channels.
// ============================================================

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    // Plugin Flutter - integra o engine Flutter ao app Android
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    // Namespace do pacote Android - identifica o app na Play Store
    namespace = "br.edu.aula.flutter_sensores_demo"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "br.edu.aula.flutter_sensores_demo"
        // IMPORTANTE: minSdk 21 = Android 5.0 Lollipop
        // Requerido pelos plugins: camera (CameraX) e geolocator
        // Referência: ZAMMETTI (2020) - recomenda minSdk 21 para apps com câmera
        minSdk = flutter.minSdkVersion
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

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
