import 'dart:io' show Platform;
import 'package:permission_handler/permission_handler.dart';

class PermissionUtils {
  /// Request storage permissions for Android
  static Future<bool> requestStoragePermissions() async {
    // Check if we're on Android
    if (isAndroid()) {
      // Request storage permissions
      final status = await Permission.storage.request();
      if (status != PermissionStatus.granted) {
        // On Android 11+, we might need to request manage external storage
        final manageStatus = await Permission.manageExternalStorage.request();
        return manageStatus == PermissionStatus.granted;
      }
      return true;
    }
    return true; // Permissions not needed on other platforms
  }
  
  /// Check if we're running on Android
  static bool isAndroid() {
    return Platform.isAndroid;
  }
}