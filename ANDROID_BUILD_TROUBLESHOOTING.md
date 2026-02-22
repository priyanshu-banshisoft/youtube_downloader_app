# Android Build Troubleshooting Guide

This document provides solutions for common build issues encountered when building the YouTube Downloader App for Android.

## JVM Compatibility Issues

### Problem
During Android builds, you might encounter JVM compatibility issues with certain plugins. The app requires JDK 17 for building.

**Error Message**:
```
Inconsistent JVM-target compatibility detected for tasks 'compileReleaseJavaWithJavac' (1.8) and 'compileReleaseKotlin' (17)
```

### Solution
Ensure you're using JDK 17 when building:

```bash
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk && flutter build apk
```

The project has been configured to use JVM 17 in the `android/app/build.gradle.kts` file:
```kotlin
compileOptions {
    sourceCompatibility = JavaVersion.VERSION_17
    targetCompatibility = JavaVersion.VERSION_17
}

kotlinOptions {
    jvmTarget = JavaVersion.VERSION_17.toString()
}

kotlin {
    jvmToolchain(17)
}
```

## Desugaring Issues with flutter_local_notifications

### Problem
The `flutter_local_notifications` plugin requires core library desugaring to be enabled for proper functionality on older Android versions.

**Error Message**:
```
Dependency ':flutter_local_notifications' requires core library desugaring to be enabled for :app
```

Or:
```
Dependency ':flutter_local_notifications' requires desugar_jdk_libs version to be 2.1.4 or above for :app
```

### Solution
1. Enable core library desugaring in `android/app/build.gradle.kts`:
   ```kotlin
   android {
       compileOptions {
           // Enable core library desugaring for flutter_local_notifications
           isCoreLibraryDesugaringEnabled = true
       }
   }
   
   dependencies {
       coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
   }
   ```

2. Add to `android/gradle.properties`:
   ```properties
   kotlin.jvm.target.validation.mode=warning
   ```

## Plugin Compatibility Issues

### Problem
Some Flutter plugins may have compatibility issues with the Kotlin version or Android Gradle Plugin version being used.

### Solution
1. Ensure all plugins are up to date by checking `pubspec.yaml`
2. Update Kotlin version in `android/build.gradle.kts` if needed:
   ```kotlin
   plugins {
       id("com.android.application") version "8.7.0" apply false
       id("org.jetbrains.kotlin.android") version "1.9.22" apply false
   }
   ```

## Gradle Build Issues

### Problem
Gradle may run out of memory during the build process, especially on systems with limited RAM.

**Error Message**:
```
OutOfMemoryError: GC overhead limit exceeded
```

### Solution
Increase Gradle memory in `android/gradle.properties`:
```properties
org.gradle.jvmargs=-Xmx8G -XX:MaxMetaspaceSize=4G -XX:ReservedCodeCacheSize=512m -XX:+HeapDumpOnOutOfMemoryError
```

The project already includes these settings for optimal build performance.

## Binary Size Issues

### Problem
The APK size may be larger than expected due to the inclusion of the yt-dlp binary.

### Solution
The project uses a single binary for all Android devices, which contributes to the APK size. For production releases, consider:
1. Using app bundles instead of APKs for optimized delivery
2. Removing unused architectures if targeting specific devices

## Build Cache Issues

### Problem
Stale build cache may cause unexpected build failures.

### Solution
Clean the build cache:
```bash
flutter clean
flutter pub get
cd android
./gradlew clean
cd ..
flutter build apk
```

## ProGuard/R8 Issues

### Problem
Code obfuscation may cause runtime issues with reflection-based code.

### Solution
The project is configured to keep necessary classes in `android/app/proguard-rules.pro`. If you encounter issues:
1. Add specific keep rules for problematic classes
2. Disable minification for testing:
   ```kotlin
   buildTypes {
       release {
           minifyEnabled false
           shrinkResources false
       }
   }
   ```

## Version Code Conflicts

### Problem
Google Play Store requires unique version codes for each release.

### Solution
Update version codes in `pubspec.yaml`:
```yaml
version: 1.0.0+<incrementing_number>
```

The build system automatically syncs these to the Android configuration.

## Signing Configuration Issues

### Problem
Release builds require proper signing configuration.

### Solution
1. Create a keystore:
   ```bash
   keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. Create `android/key.properties`:
   ```properties
   storePassword=<password>
   keyPassword=<password>
   keyAlias=upload
   storeFile=/path/to/upload-keystore.jks
   ```

3. Reference in `android/app/build.gradle.kts`:
   ```kotlin
   signingConfigs {
       create("release") {
           keyAlias = keystoreProperties["keyAlias"] as String
           keyPassword = keystoreProperties["keyPassword"] as String
           storeFile = file(keystoreProperties["storeFile"] as String)
           storePassword = keystoreProperties["storePassword"] as String
       }
   }
   ```

## Conclusion

These troubleshooting steps should resolve most common Android build issues. If you encounter other problems, please check:
1. Flutter doctor output: `flutter doctor`
2. Gradle logs with `--verbose` flag
3. Plugin documentation for specific requirements