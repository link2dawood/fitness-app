import java.util.Properties

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.forge.fitness"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.forge.fitness"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    val signingPropertiesFile = rootProject.file("key.properties")
    val signingProperties = Properties()
    if (signingPropertiesFile.exists()) {
        signingPropertiesFile.inputStream().use(signingProperties::load)
    }

    val uploadKey = signingProperties.getProperty("storeFile")
        ?.takeIf { it.isNotBlank() }?.let { file(it) }
    signingConfigs {
        create("release") {
            keyAlias = signingProperties.getProperty("keyAlias")
            keyPassword = signingProperties.getProperty("keyPassword")
            storeFile = uploadKey
            storePassword = signingProperties.getProperty("storePassword")
        }
    }

    val checkUploadKey = tasks.register("checkUploadKey") {
        val configured = listOf("keyAlias", "storePassword", "keyPassword").all {
            val value = signingProperties.getProperty(it)
            !value.isNullOrBlank() && !value.startsWith("REPLACE_WITH_")
        }
        val debugKey = signingProperties.getProperty("keyAlias").equals("androiddebugkey", true)
        doLast {
            check(configured && !debugKey && uploadKey?.isFile == true) {
                "Configure a non-debug upload key in android/key.properties. " +
                    "See android/key.properties.example. Preserve existing upload keys."
            }
        }
    }
    tasks.matching { it.name == "preReleaseBuild" }.configureEach {
        dependsOn(checkUploadKey)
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
