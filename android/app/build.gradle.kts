import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Kunci Google Maps untuk layar alamat. Kunci tidak di-commit; nilainya dibaca
// dari salah satu sumber berikut (yang pertama terisi menang):
//
// 1. `--dart-define=MAPS_API_KEY=...` saat `flutter run`/`flutter build`.
//    Flutter meneruskannya ke Gradle sebagai properti `dart-defines` berupa
//    daftar entri base64.
// 2. `MAPS_API_KEY=...` di `android/local.properties` (sudah di-gitignore).
//
// Ambang kosong berarti aplikasi tetap jalan dengan placeholder peta, tanpa
// pernah membuat `MapView` (lihat lib/core/config/maps_config.dart).
val mapsApiKey: String = run {
    fun decodeDartDefines(raw: String?): String {
        val entries = raw?.split(',') ?: return ""
        for (entry in entries) {
            val decoded = try {
                String(Base64.getDecoder().decode(entry), Charsets.UTF_8)
            } catch (error: IllegalArgumentException) {
                continue
            }
            val prefix = "MAPS_API_KEY="
            if (decoded.startsWith(prefix)) return decoded.removePrefix(prefix).trim()
        }
        return ""
    }

    val fromProperties = Properties().apply {
        val file = rootProject.file("local.properties")
        if (file.exists()) file.inputStream().use { load(it) }
    }.getProperty("MAPS_API_KEY")?.trim().orEmpty()

    fromProperties.ifEmpty { decodeDartDefines(project.findProperty("dart-defines") as String?) }
}

android {
    namespace = "com.davai.bersihin"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.davai.bersihin"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Dipakai AndroidManifest.xml pada <meta-data com.google.android.geo.API_KEY>.
        manifestPlaceholders["mapsApiKey"] = mapsApiKey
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
