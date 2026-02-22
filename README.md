# YouTube Downloader App

A cross-platform Flutter application for downloading YouTube videos with SnapTube-style overlay functionality.

## Features

- Download YouTube videos in various formats (MP3, 360p, 720p, 1080p)
- View download progress with speed and percentage
- Manage downloaded files
- Integrated media player
- SnapTube-style overlay for quick downloads
- Dark mode support
- Material 3 design
- **Client-side processing** - no server required

## Client-Side Implementation

This app implements yt-dlp directly on the device, eliminating the need for a backend server:

- All processing happens locally on the device
- No external server communication required
- Complete offline functionality
- Privacy - no data sent to external servers

See [CLIENT_SIDE_IMPLEMENTATION.md](CLIENT_SIDE_IMPLEMENTATION.md) for detailed implementation information.

## Platform-Specific Documentation

- **Android**: See [ANDROID_SUMMARY.md](ANDROID_SUMMARY.md) for a complete overview of the Android implementation
  - [ANDROID_SETUP.md](ANDROID_SETUP.md) - Setup instructions
  - [ANDROID_IMPLEMENTATION.md](ANDROID_IMPLEMENTATION.md) - Technical implementation details
  - [ANDROID_TESTING.md](ANDROID_TESTING.md) - Testing guide
  - [ANDROID_FAQ.md](ANDROID_FAQ.md) - Frequently asked questions

## Setup Instructions

### 1. Flutter Setup

1. Install Flutter SDK (version 3.0 or higher)
2. Clone this repository
3. Run `flutter pub get` to install dependencies
4. Run `flutter pub run build_runner build` to generate code for models

### 2. Adding yt-dlp Binaries

This app requires platform-specific yt-dlp binaries:

1. Download the appropriate yt-dlp binaries for each platform:
   - Android: [yt-dlp Android binary](https://github.com/yt-dlp/yt-dlp/releases)
   - iOS: [yt-dlp iOS binary](https://github.com/yt-dlp/yt-dlp/releases)
   - Windows: [yt-dlp Windows executable](https://github.com/yt-dlp/yt-dlp/releases)
   - macOS: [yt-dlp macOS binary](https://github.com/yt-dlp/yt-dlp/releases)
   - Linux: [yt-dlp Linux binary](https://github.com/yt-dlp/yt-dlp/releases)

2. Place the binaries in the `assets/bin/` directory:
   - `yt-dlp_android` for Android
   - `yt-dlp_ios` for iOS
   - `yt-dlp.exe` for Windows
   - `yt-dlp_macos` for macOS
   - `yt-dlp_linux` for Linux

3. For Android, you can use the provided setup script:
   ```bash
   ./setup_binaries.sh
   ```

### 3. Configure the App

1. For Android, add the following permissions to `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.MANAGE_EXTERNAL_STORAGE" />
```

2. For iOS, add the following to `ios/Runner/Info.plist`:

```xml
<key>NSPhotoLibraryAddUsageDescription</key>
<string>This app needs access to save downloaded videos</string>
```

### 4. Run the App

1. Connect a device or start an emulator
2. Run `flutter run` to build and deploy the app

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── video_info.dart       # Video information model
│   ├── download_task.dart    # Download task model
│   └── app_settings.dart     # App settings model
├── providers/                # Riverpod providers
│   ├── settings_provider.dart # Settings provider
│   ├── youtube_provider.dart  # YouTube provider
│   └── download_provider.dart # Download provider
├── services/                 # Business logic services
│   ├── youtube_client_service.dart # Client-side YouTube service
│   ├── youtube_service.dart   # YouTube service wrapper
│   ├── download_service.dart  # Download service
│   ├── settings_service.dart  # Settings service
│   └── binary_manager.dart    # Binary management service
├── ui/
│   ├── screens/
│   │   ├── home_screen.dart       # Home screen
│   │   ├── video_info_screen.dart # Video info screen
│   │   └── downloads_screen.dart  # Downloads screen
│   └── widgets/
│       ├── url_input_widget.dart     # URL input widget
│       ├── video_info_widget.dart    # Video info display widget
│       ├── format_selector_widget.dart # Format selector widget
│       ├── download_item_widget.dart   # Download item widget
│       └── youtube_overlay.dart        # SnapTube-style overlay
└── utils/
    ├── clipboard_detector.dart     # Clipboard monitoring
    └── sharing_intent_handler.dart # Sharing intent handling
```

## Dependencies Used

- `flutter_riverpod` - State management
- `http` - HTTP requests (for fallback)
- `path_provider` - Access to device storage
- `permission_handler` - Handle permissions
- `shared_preferences` - Store app settings
- `video_player` - Play downloaded videos
- `chewie` - Enhanced video player UI
- `fluttertoast` - Display toast messages
- `url_launcher` - Open URLs
- `receive_sharing_intent` - Handle sharing intents
- `flutter_local_notifications` - Show download notifications
- `dio` - Advanced HTTP client (for fallback)
- `freezed` - Immutable models
- `json_serializable` - JSON serialization
- `uuid` - Generate unique IDs
- `process_runner` - Execute system processes
- `ffi` - Foreign Function Interface (for binary integration)
- `file_picker` - Select files
- `open_file` - Open downloaded files

## Building for Release

### Android

1. Create a keystore: `keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
2. Create `android/key.properties` with your keystore details
3. Build APK: `flutter build apk`
4. Build App Bundle: `flutter build appbundle`

### Android Build Troubleshooting

#### JVM Compatibility Issues

During Android builds, you might encounter JVM compatibility issues with certain plugins. The app requires JDK 17 for building.

**Error**: `Inconsistent JVM-target compatibility detected for tasks 'compileReleaseJavaWithJavac' (1.8) and 'compileReleaseKotlin' (17)`

**Solution**: Ensure you're using JDK 17 when building:
```bash
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk && flutter build apk
```

#### Desugaring Issues with flutter_local_notifications

**Error**: `Dependency ':flutter_local_notifications' requires core library desugaring to be enabled`

**Solution**: 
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

These configurations have been added to the project to resolve these common build issues.

### iOS

1. Update version in `pubspec.yaml`
2. Build: `flutter build ios`

## License

This project is licensed under the MIT License - see the LICENSE file for details.