# YouTube Downloader App - Project Summary

This document provides an overview of the YouTube Downloader App project structure and key components.

## Project Structure

```
/save_data/work/dgpl/youtube_downloader_app/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── models/                   # Data models
│   │   ├── video_info.dart       # Video information model
│   │   ├── download_task.dart    # Download task model
│   │   └── app_settings.dart     # App settings model
│   ├── providers/                # Riverpod providers
│   │   ├── settings_provider.dart # Settings provider
│   │   ├── youtube_provider.dart  # YouTube provider
│   │   └── download_provider.dart # Download provider
│   ├── services/                 # Business logic services
│   │   ├── youtube_service.dart   # YouTube service
│   │   ├── download_service.dart  # Download service
│   │   └── settings_service.dart  # Settings service
│   ├── ui/
│   │   ├── screens/
│   │   │   ├── home_screen.dart       # Home screen
│   │   │   ├── video_info_screen.dart # Video info screen
│   │   │   └── downloads_screen.dart  # Downloads screen
│   │   └── widgets/
│   │       ├── url_input_widget.dart     # URL input widget
│   │       ├── video_info_widget.dart    # Video info display widget
│   │       ├── format_selector_widget.dart # Format selector widget
│   │       ├── download_item_widget.dart   # Download item widget
│   │       └── youtube_overlay.dart        # SnapTube-style overlay
│   └── utils/
│       ├── clipboard_detector.dart     # Clipboard monitoring
│       └── sharing_intent_handler.dart # Sharing intent handling
├── test/                         # Test files
│   └── widget_test.dart          # Widget tests
├── assets/                       # Asset files
│   └── ic_launcher.xml           # App icon
├── android/                      # Android-specific files
│   └── app/
│       └── build.gradle.kts      # Android build configuration
├── android_config.xml            # Android configuration
├── ios_config.plist              # iOS configuration
├── pubspec.yaml                  # Flutter dependencies
├── README.md                     # Project documentation
├── ANDROID_BUILD_TROUBLESHOOTING.md # Android build troubleshooting guide
├── LICENSE                       # License information
├── CHANGELOG.md                  # Version history
├── CONTRIBUTING.md               # Contribution guidelines
├── CODE_OF_CONDUCT.md            # Code of conduct
├── .gitignore                    # Git ignore rules
├── analysis_options.yaml         # Dart analysis options
├── backend_api.py                # Backend API implementation
├── backend_requirements.txt      # Backend dependencies
├── backend_api.md                # Backend API documentation
├── Dockerfile                    # Docker configuration
├── docker-compose.yml            # Docker Compose configuration
├── run_backend.sh                # Backend run script
├── Makefile                      # Build automation
└── youtube_downloader_app.zip    # Exported project (if created)
```

## Key Components

### 1. Main Application (lib/main.dart)
- Entry point of the Flutter application
- Sets up Riverpod providers
- Implements Material 3 design with dark mode support
- Integrates overlay functionality for SnapTube-style experience

### 2. Data Models (lib/models/)
- **VideoInfo**: Represents YouTube video information (title, thumbnail, duration, formats)
- **DownloadTask**: Represents a download task with progress tracking
- **AppSettings**: Stores user preferences (dark mode, last download choice, etc.)

### 3. Providers (lib/providers/)
- **SettingsProvider**: Manages app settings using Riverpod
- **YouTubeProvider**: Fetches video information using the YouTube service
- **DownloadProvider**: Manages download tasks using the download service

### 4. Services (lib/services/)
- **YouTubeService**: Handles communication with the backend API to fetch video info
- **DownloadService**: Manages download tasks and progress tracking
- **SettingsService**: Handles persistent storage of app settings

### 5. UI Components (lib/ui/)
- **Screens**: Main application screens (Home, Video Info, Downloads)
- **Widgets**: Reusable UI components (URL input, video info display, format selector, etc.)

### 6. Utilities (lib/utils/)
- **ClipboardDetector**: Monitors clipboard for YouTube URLs
- **SharingIntentHandler**: Handles sharing intents from other apps

### 7. Backend API (backend_api.py)
- Flask-based API that uses yt-dlp to extract YouTube video information
- Provides endpoints for video info and download initiation
- Docker support for easy deployment

## Features Implemented

1. **Cross-platform Support**: Works on Android, iOS, and Desktop
2. **Clean Architecture**: Separation of concerns with UI, business logic, and data layers
3. **State Management**: Uses Riverpod for predictable state management
4. **URL Input**: Paste YouTube URLs to fetch video information
5. **Video Information**: Display title, thumbnail, and duration
6. **Format Selection**: Choose from MP3, 360p, 720p, and 1080p formats
7. **Download Manager**: Track download progress with speed and percentage
8. **Media Player**: Play downloaded videos within the app
9. **SnapTube-style Overlay**: Quick download overlay when sharing YouTube URLs
10. **Dark Mode**: Material 3 design with dark mode support
11. **Persistent Settings**: Remember user preferences across sessions

## Backend API

The app requires a backend API to extract YouTube video information. The implementation uses:

- **yt-dlp**: A youtube-dl fork with additional features and fixes
- **Flask**: Lightweight Python web framework
- **Docker**: Containerization support for easy deployment

## Android Build Troubleshooting

Common build issues and their solutions are documented in [ANDROID_BUILD_TROUBLESHOOTING.md](ANDROID_BUILD_TROUBLESHOOTING.md). This includes:

- JVM compatibility issues with plugins
- Desugaring requirements for flutter_local_notifications
- Gradle memory issues
- Plugin compatibility problems

## Getting Started

1. **Flutter App**:
   - Run `flutter pub get` to install dependencies
   - Run `flutter pub run build_runner build` to generate model files
   - Run `flutter run` to start the app

2. **Backend API**:
   - Run `pip install -r backend_requirements.txt` to install dependencies
   - Run `python backend_api.py` to start the API
   - Or use Docker: `docker-compose up`

## Dependencies

### Flutter App
- flutter_riverpod: State management
- http: HTTP requests
- path_provider: Access device storage
- shared_preferences: Persistent settings
- video_player: Play downloaded videos
- chewie: Enhanced video player UI
- uuid: Generate unique IDs

### Backend API
- Flask: Web framework
- yt-dlp: YouTube video extraction

This project provides a complete foundation for a YouTube downloader app with all the requested features. The modular architecture makes it easy to extend and maintain.