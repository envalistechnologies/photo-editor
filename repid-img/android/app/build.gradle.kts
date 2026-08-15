import java.io.FileInputStream
import java.util.Properties

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.envalistechnologies.repidimg"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.envalistechnologies.repidimg"
        minSdk = 24
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias") ?: project.findProperty("MYAPP_UPLOAD_KEY_ALIAS") as String? ?: "my-key-alias"
            keyPassword = keystoreProperties.getProperty("keyPassword") ?: project.findProperty("MYAPP_UPLOAD_KEY_PASSWORD") as String? ?: "PrinceP"
            storeFile = keystoreProperties.getProperty("storeFile")?.let { file(it) } 
                ?: project.findProperty("MYAPP_UPLOAD_STORE_FILE")?.let { file(it as String) } 
                ?: file("my-upload-key.keystore")
            storePassword = keystoreProperties.getProperty("storePassword") ?: project.findProperty("MYAPP_UPLOAD_STORE_PASSWORD") as String? ?: "PrinceP"
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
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
