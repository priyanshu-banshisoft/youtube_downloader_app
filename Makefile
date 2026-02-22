# Makefile for YouTube Downloader App

# Variables
FLUTTER := flutter
DART := dart
PYTHON := python3

# Default target
.PHONY: all
all: help

# Help target
.PHONY: help
help:
	@echo "YouTube Downloader App Makefile"
	@echo "Usage:"
	@echo "  make setup-flutter    - Setup Flutter project"
	@echo "  make setup-binaries   - Setup yt-dlp binaries"
	@echo "  make build-runner     - Run Flutter build runner"
	@echo "  make test             - Run Flutter tests"
	@echo "  make android-setup    - Verify Android setup"
	@echo "  make android-run      - Run on connected Android device"
	@echo "  make android-build    - Build Android APK"
	@echo "  make clean            - Clean build artifacts"

# Setup Flutter project
.PHONY: setup-flutter
setup-flutter:
	$(FLUTTER) pub get
	$(FLUTTER) pub run build_runner build --delete-conflicting-outputs

# Setup yt-dlp binaries
.PHONY: setup-binaries
setup-binaries:
	./setup_binaries.sh

# Run Flutter build runner
.PHONY: build-runner
build-runner:
	$(FLUTTER) pub run build_runner build --delete-conflicting-outputs

# Run Flutter tests
.PHONY: test
test:
	$(FLUTTER) test

# Verify Android setup
.PHONY: android-setup
android-setup:
	./verify_android_setup.sh

# Run on connected Android device
.PHONY: android-run
android-run:
	$(FLUTTER) run

# Build Android APK
.PHONY: android-build
android-build:
	$(FLUTTER) build apk

# Clean build artifacts
.PHONY: clean
clean:
	$(FLUTTER) clean
	rm -rf build/
	rm -rf .dart_tool/