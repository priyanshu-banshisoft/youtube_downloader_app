# Android Setup for YouTube Downloader App

## Prerequisites

1. Android Studio installed
2. Android NDK (Native Development Kit) installed
3. Flutter SDK properly configured

## Setting up yt-dlp for Android

### Option 1: Using Pre-compiled Binary (Recommended for simplicity)

1. Download the Android ARM binary for yt-dlp:
   ```bash
   mkdir -p assets/bin
   curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp -o assets/bin/yt-dlp_android
   chmod +x assets/bin/yt-dlp_android
   ```

### Option 2: Cross-compiling for Android (Advanced)

If the pre-compiled binary doesn't work, you can cross-compile for Android:

1. Install the Android NDK
2. Set up the toolchain:
   ```bash
   # Set up environment variables
   export ANDROID_NDK_HOME=/path/to/your/android/ndk
   export TOOLCHAIN=$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64
   export API=21  # Minimum API level
   
   # For ARM64
   export AR=$TOOLCHAIN/bin/aarch64-linux-android-ar
   export CC=$TOOLCHAIN/bin/aarch64-linux-android$API-clang
   export AS=$CC
   export CXX=$TOOLCHAIN/bin/aarch64-linux-android$API-clang++
   export LD=$TOOLCHAIN/bin/aarch64-linux-android-ld
   export RANLIB=$TOOLCHAIN/bin/aarch64-linux-android-ranlib
   export STRIP=$TOOLCHAIN/bin/aarch64-linux-android-strip
   
   # Clone yt-dlp
   git clone https://github.com/yt-dlp/yt-dlp.git
   cd yt-dlp
   
   # Build for Android
   make pyarmor
   $CC -o yt-dlp_android main.c -ldl -lm
   ```

## Android Manifest Permissions

Ensure the following permissions are in your `AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.MANAGE_EXTERNAL_STORAGE" />
```

## Testing the Setup

1. Run the app:
   ```bash
   flutter run
   ```

2. Check if the binary is properly extracted and executable:
   - The app should automatically extract the binary from assets to the app's documents directory
   - The `BinaryManager` class handles making it executable

## Troubleshooting

1. If you get "Permission denied" errors:
   - Ensure the binary has execute permissions
   - Check that your Android version allows executing binaries from the app directory

2. If the binary fails to run:
   - Try a different architecture binary
   - Ensure the binary is compatible with your target Android version

3. If downloads fail:
   - Check internet permissions
   - Verify storage permissions are granted
   - Ensure the download directory is writable