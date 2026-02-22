#!/bin/bash

# YouTube Downloader App - Android Verification Script
# This script verifies that all Android-specific components are properly set up

echo "=============================================="
echo "YouTube Downloader App - Android Verification"
echo "=============================================="

# Check if required directories exist
echo "Checking directories..."
if [ ! -d "assets" ]; then
  echo "ERROR: assets directory not found"
  exit 1
fi

if [ ! -d "assets/bin" ]; then
  echo "ERROR: assets/bin directory not found"
  exit 1
fi

echo "✓ Directory structure is correct"

# Check if required binaries exist
echo "Checking binaries..."
REQUIRED_BINARIES=("yt-dlp_android" "yt-dlp_linux" "yt-dlp.exe" "yt-dlp_macos")

for binary in "${REQUIRED_BINARIES[@]}"; do
  if [ ! -f "assets/bin/$binary" ]; then
    echo "ERROR: Required binary assets/bin/$binary not found"
    exit 1
  fi
  echo "✓ $binary exists"
done

# Check binary permissions
echo "Checking binary permissions..."
if [ ! -x "assets/bin/yt-dlp_android" ]; then
  echo "WARNING: yt-dlp_android is not executable"
  echo "Run: chmod +x assets/bin/yt-dlp_android"
else
  echo "✓ yt-dlp_android is executable"
fi

# Check pubspec.yaml
echo "Checking pubspec.yaml..."
if ! grep -q "assets/bin/yt-dlp_android" pubspec.yaml; then
  echo "WARNING: yt-dlp_android not listed in pubspec.yaml assets"
else
  echo "✓ yt-dlp_android listed in pubspec.yaml"
fi

# Check Android config
echo "Checking Android configuration..."
if [ ! -f "android_config.xml" ]; then
  echo "WARNING: android_config.xml not found"
else
  echo "✓ android_config.xml exists"
  
  # Check for required permissions
  if grep -q "android.permission.INTERNET" android_config.xml; then
    echo "✓ INTERNET permission configured"
  else
    echo "WARNING: INTERNET permission not found in android_config.xml"
  fi
  
  if grep -q "android.permission.WRITE_EXTERNAL_STORAGE" android_config.xml; then
    echo "✓ WRITE_EXTERNAL_STORAGE permission configured"
  else
    echo "WARNING: WRITE_EXTERNAL_STORAGE permission not found in android_config.xml"
  fi
  
  if grep -q "android.permission.MANAGE_EXTERNAL_STORAGE" android_config.xml; then
    echo "✓ MANAGE_EXTERNAL_STORAGE permission configured"
  else
    echo "WARNING: MANAGE_EXTERNAL_STORAGE permission not found in android_config.xml"
  fi
fi

# Check documentation files
echo "Checking documentation..."
REQUIRED_DOCS=("ANDROID_SETUP.md" "ANDROID_IMPLEMENTATION.md" "ANDROID_TESTING.md" "ANDROID_FAQ.md" "ANDROID_SUMMARY.md")

for doc in "${REQUIRED_DOCS[@]}"; do
  if [ ! -f "$doc" ]; then
    echo "WARNING: Documentation file $doc not found"
  else
    echo "✓ $doc exists"
  fi
done

echo "=============================================="
echo "Verification complete!"
echo "=============================================="
echo "Next steps:"
echo "1. Connect an Android device or start an emulator"
echo "2. Run: flutter run"
echo "3. Test the app functionality"
echo ""
echo "For detailed testing instructions, see ANDROID_TESTING.md"