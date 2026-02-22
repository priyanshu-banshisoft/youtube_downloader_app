import 'dart:async';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ClipboardDetector {
  Timer? _timer;
  String? _lastClipboardContent;

  /// Start monitoring clipboard for YouTube URLs
  void startMonitoring(Function(String) onYouTubeUrlDetected) {
    _timer = Timer.periodic(Duration(seconds: 60), (timer) async {
      await _checkClipboard(onYouTubeUrlDetected);
    });
  }

  /// Stop monitoring clipboard
  void stopMonitoring() {
    _timer?.cancel();
  }

  /// Check clipboard for YouTube URLs
  Future<void> _checkClipboard(Function(String) onYouTubeUrlDetected) async {
    try {
      final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
      final content = clipboardData?.text;

      // Check if content is a YouTube URL and different from last check
      if (content != null && 
          content != _lastClipboardContent && 
          _isYouTubeUrl(content)) {
        _lastClipboardContent = content;
        onYouTubeUrlDetected(content);
      }
    } catch (e, stackTrace) {
      // Report clipboard errors
      try {
        final platform = MethodChannel('youtube_downloader_app/errors');
        await platform.invokeMethod('addError', {
          'type': 'Clipboard',
          'message': e.toString(),
          'stackTrace': stackTrace.toString(),
        });
      } catch (reportError) {
        // Silently ignore errors in error reporting
      }
    }
  }

  /// Check if string is a YouTube URL
  bool _isYouTubeUrl(String text) {
    return text.contains('youtube.com') || text.contains('youtu.be');
  }

  /// Show a toast notification
  void showToast(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }
}