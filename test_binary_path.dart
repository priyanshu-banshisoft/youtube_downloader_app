import 'dart:io';
import 'package:path_provider/path_provider.dart';

void main() async {
  // Simulate the path construction from BinaryManager
  final directory = await getApplicationDocumentsDirectory();
  print('Application documents directory: ${directory.path}');
  
  final binaryDir = Directory('${directory.path}/bin');
  print('Binary directory path: ${binaryDir.path}');
  
  // Create binary directory if it doesn't exist
  if (!await binaryDir.exists()) {
    await binaryDir.create(recursive: true);
    print('Created binary directory');
  }
  
  // Determine the binary name based on platform
  final binaryName = _getBinaryName();
  print('Binary name: $binaryName');
  
  final binaryPath = '${binaryDir.path}/$binaryName';
  print('Full binary path: $binaryPath');
  
  final file = File(binaryPath);
  print('File exists: ${await file.exists()}');
}

String _getBinaryName() {
  if (Platform.isAndroid) {
    return 'yt-dlp_android';
  } else if (Platform.isIOS) {
    return 'yt-dlp_ios';
  } else if (Platform.isWindows) {
    return 'yt-dlp.exe';
  } else if (Platform.isMacOS) {
    return 'yt-dlp_macos';
  } else if (Platform.isLinux) {
    return 'yt-dlp_linux';
  }
  return 'yt-dlp'; // Default
}