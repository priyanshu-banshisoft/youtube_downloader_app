#!/bin/bash

# Verification script for YouTube Downloader App

echo "Verifying YouTube Downloader App project structure..."

# Check if required directories exist
REQUIRED_DIRS=("lib" "lib/models" "lib/providers" "lib/services" "lib/ui" "lib/ui/screens" "lib/ui/widgets" "lib/utils" "test" "assets" "assets/bin")
for dir in "${REQUIRED_DIRS[@]}"; do
    if [ ! -d "/save_data/work/dgpl/youtube_downloader_app/$dir" ]; then
        echo "ERROR: Directory $dir is missing"
        exit 1
    else
        echo "✓ Directory $dir exists"
    fi
done

# Check if required files exist
REQUIRED_FILES=(
    "lib/main.dart"
    "lib/models/video_info.dart"
    "lib/models/download_task.dart"
    "lib/models/app_settings.dart"
    "lib/providers/settings_provider.dart"
    "lib/providers/youtube_provider.dart"
    "lib/providers/download_provider.dart"
    "lib/services/youtube_client_service.dart"
    "lib/services/youtube_service.dart"
    "lib/services/download_service.dart"
    "lib/services/settings_service.dart"
    "lib/services/binary_manager.dart"
    "lib/ui/screens/home_screen.dart"
    "lib/ui/screens/video_info_screen.dart"
    "lib/ui/screens/downloads_screen.dart"
    "lib/ui/widgets/url_input_widget.dart"
    "lib/ui/widgets/video_info_widget.dart"
    "lib/ui/widgets/format_selector_widget.dart"
    "lib/ui/widgets/download_item_widget.dart"
    "lib/ui/widgets/youtube_overlay.dart"
    "lib/utils/clipboard_detector.dart"
    "lib/utils/sharing_intent_handler.dart"
    "pubspec.yaml"
    "README.md"
    "LICENSE"
    "CLIENT_SIDE_IMPLEMENTATION.md"
    "CLIENT_SIDE_APPROACH.md"
)

for file in "${REQUIRED_FILES[@]}"; do
    if [ ! -f "/save_data/work/dgpl/youtube_downloader_app/$file" ]; then
        echo "ERROR: File $file is missing"
        exit 1
    else
        echo "✓ File $file exists"
    fi
done

# Check if generated files exist
GENERATED_FILES=(
    "lib/models/video_info.freezed.dart"
    "lib/models/video_info.g.dart"
    "lib/models/download_task.freezed.dart"
    "lib/models/download_task.g.dart"
    "lib/models/app_settings.freezed.dart"
    "lib/models/app_settings.g.dart"
)

for file in "${GENERATED_FILES[@]}"; do
    if [ ! -f "/save_data/work/dgpl/youtube_downloader_app/$file" ]; then
        echo "ERROR: Generated file $file is missing"
        exit 1
    else
        echo "✓ Generated file $file exists"
    fi
done

echo "✓ All required files and directories are present"

# Check if helper scripts exist
HELPER_SCRIPTS=(
    "setup_binaries.sh"
    "verify_project.sh"
)

for script in "${HELPER_SCRIPTS[@]}"; do
    if [ ! -f "/save_data/work/dgpl/youtube_downloader_app/$script" ]; then
        echo "ERROR: Helper script $script is missing"
        exit 1
    else
        echo "✓ Helper script $script exists"
    fi
done

# Check if zip file was created
if [ -f "/save_data/work/dgpl/youtube_downloader_app.zip" ]; then
    echo "✓ Project zip file created successfully"
else
    echo "WARNING: Project zip file not found"
fi

echo "Verification complete!"