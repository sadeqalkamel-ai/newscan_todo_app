plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.newscan.todo"
    compileSdk = 34
    
    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = "1.8"
    }

    defaultConfig {
        applicationId = "com.newscan.todo"
        minSdk = flutter.minSdkVersion
        targetSdk = 34
        versionCode = 1
        versionName = "1.0.0"
    }

    buildTypes {
        getByName("release") {
            // ⬇️ هذا هو الحل: إما minifyEnabled أو isShrinkResources
            isMinifyEnabled = false     // ⬅️ اجعله false (إلغاء تقليص الكود)
            isShrinkResources = false   // ⬅️ اجعله false أيضاً (إلغاء تقليص الموارد)
            
            // أو بدلاً من ذلك، يمكنك تمكين الاثنين معاً:
            // isMinifyEnabled = true     // ⬅️ لتقليص الكود
            // isShrinkResources = true   // ⬅️ لتقليص الموارد (يتطلب minifyEnabled)
            
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
    implementation("org.jetbrains.kotlin:kotlin-stdlib-jdk7")
}
