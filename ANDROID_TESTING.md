# Android Testing Guide for YouTube Downloader App

## Prerequisites

1. Android device or emulator running Android 5.0 (API level 21) or higher
2. Flutter SDK properly configured
3. Android Studio with Flutter and Dart plugins installed

## Setup Instructions

### 1. Prepare yt-dlp Binary

Before running the app, ensure you have the Android binary for yt-dlp:

```bash
# Run the setup script
./setup_binaries.sh

# Or manually download the Android binary
mkdir -p assets/bin
curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp -o assets/bin/yt-dlp_android
chmod +x assets/bin/yt-dlp_android
```

### 2. Connect Android Device

Connect your Android device via USB and enable Developer Options and USB Debugging, or start an Android emulator.

### 3. Verify Setup

Check that Flutter recognizes your device:
```bash
flutter devices
```

## Running the App

### 1. Basic Run

```bash
flutter run
```

### 2. Run on Specific Device

If you have multiple devices connected:
```bash
# List devices
flutter devices

# Run on specific device
flutter run -d <device_id>
```

## Testing Scenarios

### 1. Core Functionality Tests

#### a. Video Information Extraction
1. Open the app
2. Paste a valid YouTube URL in the input field:
   - Example: `https://www.youtube.com/watch?v=dQw4w9WgXcQ`
3. Tap the send button
4. Verify that:
   - Video title is displayed correctly
   - Thumbnail is shown
   - Available formats are listed
   - Duration is displayed

#### b. Format Selection
1. After loading video information
2. Select different formats (audio, 360p, 720p, etc.)
3. Verify that:
   - Format selection works correctly
   - UI updates to show selected format

#### c. Download Process
1. Select a format and initiate download
2. Verify that:
   - Download starts immediately
   - Progress bar updates correctly
   - Download completes successfully
   - File is saved to the downloads directory

### 2. Edge Case Tests

#### a. Invalid URLs
1. Enter an invalid URL (e.g., "not a url")
2. Verify that:
   - App shows appropriate error message
   - Does not crash

#### b. Non-YouTube URLs
1. Enter a valid URL that is not YouTube (e.g., "https://www.google.com")
2. Verify that:
   - App shows appropriate error message
   - Does not crash

#### c. Network Issues
1. Turn off Wi-Fi/data on the device
2. Try to download a video
3. Verify that:
   - App handles network errors gracefully
   - Shows appropriate error message

### 3. Background Functionality Tests

#### a. Clipboard Monitoring
1. Copy a YouTube URL to clipboard while app is running
2. Verify that:
   - Overlay appears automatically
   - Video information loads correctly

#### b. Sharing Intent
1. From another app, share a YouTube URL to this app
2. Verify that:
   - App receives the shared URL
   - Video information loads correctly

### 4. UI Tests

#### a. Dark Mode
1. Toggle dark mode in the app
2. Verify that:
   - UI switches to dark theme
   - All elements are properly styled

#### b. Navigation
1. Navigate between Home and Downloads tabs
2. Verify that:
   - Navigation works smoothly
   - State is preserved correctly

#### c. Downloads Screen
1. Download a few videos
2. Navigate to Downloads screen
3. Verify that:
   - All downloads are listed
   - Progress is displayed correctly
   - Completed downloads show proper status

## Performance Tests

### 1. Memory Usage
- Monitor memory usage during video information extraction
- Monitor memory usage during download process

### 2. Battery Usage
- Observe battery drain during downloads
- Check if background processes consume excessive battery

### 3. Storage Usage
- Verify downloaded files are stored in correct location
- Check that storage is properly managed

## Security Tests

### 1. Permissions
1. Verify that only necessary permissions are requested
2. Check that permissions are properly handled:
   - App should function with granted permissions
   - App should gracefully handle denied permissions

### 2. Data Privacy
1. Verify that video URLs are not sent to external servers
2. Confirm that all processing happens locally on the device

## Automated Testing

### 1. Unit Tests
Run unit tests:
```bash
flutter test
```

### 2. Widget Tests
Run widget tests:
```bash
flutter test
```

### 3. Integration Tests
Run integration tests:
```bash
flutter drive --target=test_driver/app.dart
```

## Debugging Common Issues

### 1. Binary Not Found
**Symptom**: "yt-dlp binary not found" error
**Solution**:
- Ensure yt-dlp_android binary exists in assets/bin
- Run setup_binaries.sh script
- Clean and rebuild the app:
  ```bash
  flutter clean
  flutter pub get
  flutter run
  ```

### 2. Permission Denied
**Symptom**: "Permission denied" when executing binary
**Solution**:
- Ensure binary has execute permissions:
  ```bash
  chmod +x assets/bin/yt-dlp_android
  ```
- Check that device allows executing binaries from app directory

### 3. Download Failures
**Symptom**: Downloads fail with unclear errors
**Solution**:
- Check internet connectivity
- Verify storage permissions
- Check available storage space
- Look at logs for detailed error information:
  ```bash
  flutter logs
  ```

### 4. Overlay Not Appearing
**Symptom**: YouTube overlay doesn't appear when URL is copied/shared
**Solution**:
- Verify clipboard monitoring is working
- Check sharing intent handling
- Look at logs for errors

## Logging and Diagnostics

### 1. View Logs
```bash
flutter logs
```

### 2. Enable Verbose Logging
In `main.dart`, add:
```dart
import 'package:flutter/foundation.dart';

void main() {
  if (kDebugMode) {
    // Enable verbose logging
  }
  runApp(ProviderScope(child: MyApp()));
}
```

### 3. Debug Binary Execution
Add debug prints in `YouTubeClientService` to see:
- Binary path
- Command being executed
- Process output and errors

## Performance Profiling

### 1. Flutter DevTools
Run the app with DevTools:
```bash
flutter run --profile
```

### 2. Memory Profiling
- Use Flutter DevTools Memory tab
- Check for memory leaks during downloads
- Monitor memory usage during binary execution

### 3. CPU Profiling
- Use Flutter DevTools CPU profiler
- Identify performance bottlenecks
- Optimize heavy operations

## Release Testing

### 1. Build Release APK
```bash
flutter build apk
```

### 2. Install and Test
```bash
flutter install
```

### 3. Test on Different Android Versions
- Test on Android 5.0, 8.0, 10.0, and 12.0 if possible
- Verify compatibility with different screen sizes
- Check performance on low-end devices

## Reporting Issues

When reporting issues, include:
1. Device model and Android version
2. App version
3. Steps to reproduce
4. Expected vs actual behavior
5. Screenshots if applicable
6. Log output:
   ```bash
   flutter logs
   ```