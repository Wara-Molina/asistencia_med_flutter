plugins {

    id("com.android.application")

    id("kotlin-android")

    id("dev.flutter.flutter-gradle-plugin")
}

android {

    namespace = "com.example.asistencia_med"

    compileSdk = 36

    ndkVersion = "29.0.14033849"

    defaultConfig {

        applicationId = "com.example.asistencia_med"

        minSdk = flutter.minSdkVersion

        targetSdk = 36

        versionCode = 1

        versionName = "1.0"

        multiDexEnabled = true
    }

    // JAVA

    compileOptions {

        sourceCompatibility =
            JavaVersion.VERSION_17

        targetCompatibility =
            JavaVersion.VERSION_17

        isCoreLibraryDesugaringEnabled = true
    }

    // KOTLIN

    kotlinOptions {

        jvmTarget = "17"
    }

    buildTypes {

        release {

            signingConfig =
                signingConfigs.getByName(
                    "debug"
                )
        }
    }
}

flutter {

    source = "../.."
}

dependencies {

    implementation(
        "androidx.multidex:multidex:2.0.1"
    )

    coreLibraryDesugaring(
        "com.android.tools:desugar_jdk_libs:2.0.4"
    )
}
