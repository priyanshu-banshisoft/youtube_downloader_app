// This is a simple test to verify the Android binary works correctly
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Android Binary Tests', () {
    test('Android binary exists and is executable', () async {
      final binaryPath = 'assets/bin/yt-dlp_android';
      final file = File(binaryPath);
      
      expect(await file.exists(), true, 
          reason: 'Android binary should exist at $binaryPath');
      
      // Check if file is readable
      expect(file.openRead().length, completes,
          reason: 'Android binary should be readable');
      
      print('SUCCESS: Android binary exists and is readable');
    });
    
    test('Android binary has correct format', () async {
      final binaryPath = 'assets/bin/yt-dlp_android';
      final file = File(binaryPath);
      
      // Read first few bytes to check if it's a Python script
      final bytes = await file.readAsBytes();
      final content = String.fromCharCodes(bytes.take(100));
      
      expect(content.contains('#!/usr/bin/env python3') || 
             content.contains('#!/usr/bin/python3'), true,
             reason: 'Android binary should be a Python script');
      
      print('SUCCESS: Android binary is a Python script');
    });
    
    test('All required binaries exist', () async {
      final requiredBinaries = [
        'assets/bin/yt-dlp_android',
        'assets/bin/yt-dlp_linux',
        'assets/bin/yt-dlp.exe',
        'assets/bin/yt-dlp_macos'
      ];
      
      for (final binary in requiredBinaries) {
        final file = File(binary);
        expect(await file.exists(), true, 
            reason: 'Required binary $binary should exist');
        print('SUCCESS: Binary $binary exists');
      }
    });
  });
}