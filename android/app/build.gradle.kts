plugins {

    id("com.android.application")

    id("kotlin-android")

    id("dev.flutter.flutter-gradle-plugin")
}

android {

    namespace = "com.tuapp.asistencia_med_new"

    compileSdk = 34

    ndkVersion = flutter.ndkVersion

    // ─────────────────────────────────────
    // JAVA
    // ─────────────────────────────────────

    compileOptions {

        sourceCompatibility =
            JavaVersion.VERSION_17

        targetCompatibility =
            JavaVersion.VERSION_17

        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {

        jvmTarget = "17"
    }

    // ─────────────────────────────────────
    // DEFAULT CONFIG
    // ─────────────────────────────────────

    defaultConfig {

        applicationId =
            "com.tuapp.asistencia_med_new"

        minSdk = 24

        targetSdk = 34

        versionCode =
            flutter.versionCode

        versionName =
            flutter.versionName

        multiDexEnabled = true
    }

    // ─────────────────────────────────────
    // BUILD TYPES
    // ─────────────────────────────────────

    buildTypes {

        release {

            isMinifyEnabled = false

            isShrinkResources = false

            signingConfig =
                signingConfigs.getByName("debug")
        }

        debug {

            isDebuggable = true
        }
    }

    // ─────────────────────────────────────
    // PACKAGING
    // ─────────────────────────────────────

    packaging {

        resources {

            excludes +=
                "/META-INF/{AL2.0,LGPL2.1}"
        }
    }

    // ─────────────────────────────────────
    // FLUTTER BACKGROUND SERVICE
    // ─────────────────────────────────────

    lint {

        disable += "Instantiatable"
    }
}

flutter {

    source = "../.."
}

dependencies {

    // ─────────────────────────────────────
    // MULTIDEX
    // ─────────────────────────────────────

    implementation(
        "androidx.multidex:multidex:2.0.1"
    )

    // ─────────────────────────────────────
    // DESUGARING
    // ─────────────────────────────────────

    coreLibraryDesugaring(
        "com.android.tools:desugar_jdk_libs:2.0.4"
    )
}