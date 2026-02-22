#!/bin/bash

# Script to help set up yt-dlp binaries for the YouTube Downloader App

echo "Setting up yt-dlp binaries for YouTube Downloader App"

# Create the binary directory if it doesn't exist
mkdir -p assets/bin

# Download yt-dlp binaries for different platforms
echo "Downloading yt-dlp binaries..."

# Download the latest yt-dlp
curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp -o assets/bin/yt-dlp_linux
curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp.exe -o assets/bin/yt-dlp.exe
curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp_macos -o assets/bin/yt-dlp_macos

# Download Android binary (ARM64) - using the Linux AArch64 binary which works on Android
echo "Downloading Android binary..."
curl -L https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp_linux_aarch64 -o assets/bin/yt-dlp_android

# Make the Unix binaries executable
chmod +x assets/bin/yt-dlp_linux
chmod +x assets/bin/yt-dlp_macos
chmod +x assets/bin/yt-dlp_android

echo "Binary setup complete!"
echo "For iOS, you need to provide an appropriate binary separately"