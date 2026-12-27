import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// 릴리스 서명: android/key.properties 가 꼭 있어야 한다. 없으면 출시 빌드를 멈춘다(디버그 키 폴백 없음).
// CI 는 리포 시크릿의 열쇠로 key.properties 를 만든다(.github/workflows/release.yml).
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasReleaseKey = keystorePropertiesFile.exists()
if (hasReleaseKey) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.talkverse.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }


    defaultConfig {
        applicationId = "com.talkverse.pl"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // `draft` flavor for active development (single Android package,
    // content language picked at Dart compile time via --dart-define).
    // Per-language flavors (22) for distinct Play Store apps.
    // Build commands:
    //   flutter build apk --flavor draft
    //   flutter build apk --flavor mn --dart-define=APP_FLAVOR=mn
    //   flutter build apk --flavor vi --dart-define=APP_FLAVOR=vi

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            if (hasReleaseKey) signingConfig = signingConfigs.getByName("release")
        }
    }
}

flutter {
    source = "../.."
}

gradle.taskGraph.whenReady {
    if (!hasReleaseKey && allTasks.any { it.name.contains("Release") }) {
        throw GradleException("android/key.properties 가 없어 출시 빌드를 멈춥니다 — 서명 키(Doppler)를 넣으세요(새 키를 만들지 말 것).")
    }
}
