plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")

    // Add this line
    id("com.google.gms.google-services")
}


android {
    namespace = "com.example.countdown_timer_app_7"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.countdown_timer_app_7"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

apply plugin: 'com.google.gms.google-services'
defaultConfig {
    minSdkVersion 23
}
dependencies {
    // Import the Firebase BoM (Bill of Materials)
    implementation(platform("com.google.firebase:firebase-bom:34.5.0"))

    // Add the specific Firebase SDKs you need
    implementation("com.google.firebase:firebase-analytics")

    // Add Firestore (since you’re using Firestore)
    implementation("com.google.firebase:firebase-firestore")
}



