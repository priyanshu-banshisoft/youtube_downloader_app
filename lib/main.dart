import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform, Directory;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_sharing_intent/flutter_sharing_intent.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import 'providers/settings_provider.dart';
import 'services/auto_download_service.dart';
import 'services/binary_manager.dart';
import 'services/database_service.dart';
import 'ui/screens/home_screen.dart';
import 'ui/widgets/youtube_overlay.dart';
import 'utils/clipboard_detector.dart';

void main() {
  runApp(
    ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerStatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  final ClipboardDetector _clipboardDetector = ClipboardDetector();
  // final SharingIntentHandler _sharingIntentHandler = SharingIntentHandler();
  final AutoDownloadService _autoDownloadService = AutoDownloadService();
  OverlayEntry? _overlayEntry;
  static const platform = MethodChannel('youtube_downloader_app/startup');
  static const errorPlatform = MethodChannel('youtube_downloader_app/errors');
  
  // Error collection for debugging
  List<Map<String, dynamic>> _startupErrors = [];
  List<Map<String, dynamic>> _runtimeErrors = [];
  late StreamSubscription _intentSub;
  final FlutterSharingIntent _sharingIntent = FlutterSharingIntent();


  @override
  void initState() {
    super.initState();
    _initializeAndroidCommunication();
    _initializePlatformFeatures();
    errorPlatform.setMethodCallHandler(_handleErrorMethodCall);
    _initSharingIntent();
  }

  void _initSharingIntent() {
    _sharingIntent.getInitialSharing().then((value) {
      if (value.isNotEmpty) {
        _handleSharedText(value.first.value ?? '');
        _sharingIntent.reset();
      }
    });

    _intentSub = _sharingIntent.getMediaStream().listen((value) {
      if (value.isNotEmpty) {
        _handleSharedText(value.first.value ?? '');
        _sharingIntent.reset();
      }
    });
  }

  void _handleSharedText(String text) {
    if (!text.contains('youtube.com') && !text.contains('youtu.be')) return;

    final settings = ref.read(settingsProvider);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (settings.autoDownloadEnabled &&
          settings.lastDownloadChoice != null) {
        _handleAutoDownload(text, settings.lastDownloadChoice!);
      } else {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => HomeScreen(initialUrl: text),
          ),
        );
      }
    });
  }




  @override
  void dispose() {
    _intentSub.cancel();
    _removeOverlay();
    super.dispose();
  }


  Future<void> _initializeAndroidCommunication() async {
    try {
      // Set the total number of startup tasks
      await platform.invokeMethod('setTotalStartupTasks', {'count': 4});
      await _notifyTaskCompleted();
    } catch (e) {
      final errorDetails = {
        'type': 'AndroidCommunication',
        'message': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
        'stackTrace': '',
      };
      _startupErrors.add(errorDetails);
      print('Error initializing Android communication: $e');
    }
  }
  
  Future<void> _reportErrorToAndroid(String error) async {
    try {
      await platform.invokeMethod('reportStartupError', {'error': error});
    } catch (e) {
      final errorDetails = {
        'type': 'AndroidReport',
        'message': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
        'stackTrace': '',
      };
      _runtimeErrors.add(errorDetails);
      print('Error reporting to Android: $e');
    }
  }
  
  Future<void> _notifyTaskCompleted() async {
    try {
      await platform.invokeMethod('startupTaskCompleted');
    } catch (e) {
      final errorDetails = {
        'type': 'TaskNotification',
        'message': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
        'stackTrace': '',
      };
      _runtimeErrors.add(errorDetails);
      print('Error notifying task completion: $e');
    }
  }
  
  /// Add an error to the collection
  void _addError(String type, String message, [StackTrace? stackTrace]) {
    final errorDetails = {
      'type': type,
      'message': message,
      'timestamp': DateTime.now().toIso8601String(),
      'stackTrace': stackTrace?.toString() ?? '',
    };
    _runtimeErrors.add(errorDetails);
  }
  
  /// Copy all errors to clipboard
  Future<void> _copyErrorsToClipboard() async {
    try {
      // Combine startup and runtime errors
      final allErrors = [..._startupErrors, ..._runtimeErrors];
      
      if (allErrors.isEmpty) {
        await Clipboard.setData(ClipboardData(text: 'No errors recorded'));
        return;
      }
      
      // Format errors as JSON for easy parsing
      final errorReport = {
        'timestamp': DateTime.now().toIso8601String(),
        'startupErrors': _startupErrors,
        'runtimeErrors': _runtimeErrors,
        'totalErrors': allErrors.length,
      };
      
      final jsonString = JsonEncoder.withIndent('  ').convert(errorReport);
      await Clipboard.setData(ClipboardData(text: jsonString));
      print('Errors copied to clipboard');
    } catch (e) {
      print('Failed to copy errors to clipboard: $e');
    }
  }
  
  /// Start auto-copying errors to clipboard
  void _startAutoCopyErrors() {
    // Copy errors to clipboard every 5 minutes
    Future.delayed(Duration(minutes: 5), () async {
      await _copyErrorsToClipboard();
      // Schedule next copy
      _startAutoCopyErrors();
    });
  }

  Future<void> _initializePlatformFeatures() async {
    if (Platform.isAndroid || Platform.isIOS) {
      try {
        // Task 1: Clipboard monitoring disabled
        await _notifyTaskCompleted();

        // Task 2: Sharing intent disabled
        await _notifyTaskCompleted();

        // Task 3: Initialize binary manager
        await _initializeBinaryManager();
        await _notifyTaskCompleted();

        // Task 4: Setup download path
        await _setupDefaultDownloadPath();
        await _notifyTaskCompleted();
      } catch (e, stackTrace) {
        final errorDetails = {
          'type': 'PlatformFeatures',
          'message': e.toString(),
          'timestamp': DateTime.now().toIso8601String(),
          'stackTrace': stackTrace.toString(),
        };
        _startupErrors.add(errorDetails);
        await _reportErrorToAndroid(
            'Platform features initialization error: $e');
      }
    }
  }
  
  Future<void> _initializeBinaryManager() async {
    try {
      print('Initializing binary manager...');
      final binaryPath = await BinaryManager.prepareYtDlpBinary();
      print('Binary path: $binaryPath');
      
      final isWorking = await BinaryManager.isBinaryWorking(binaryPath);
      if (!isWorking) {
        final errorDetails = {
          'type': 'BinaryManager',
          'message': 'Binary is not working: $binaryPath',
          'timestamp': DateTime.now().toIso8601String(),
          'stackTrace': '',
        };
        _startupErrors.add(errorDetails);
        await _reportErrorToAndroid('Binary is not working: $binaryPath');
      }
      
      await _notifyTaskCompleted();
    } catch (e, stackTrace) {
      final errorDetails = {
        'type': 'BinaryManager',
        'message': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
        'stackTrace': stackTrace.toString(),
      };
      _startupErrors.add(errorDetails);
      print('Error initializing binary manager: $e');
      await _reportErrorToAndroid('Binary manager initialization error: $e');
    }
  }

  /// Set up default download path and request storage permissions
  Future<void> _setupDefaultDownloadPath() async {
    try {
      print('Setting up default download path...');
      
      // Request storage permissions on Android
      if (Platform.isAndroid) {
        print('Requesting storage permissions on Android');
        final status = await Permission.storage.request();
        if (status != PermissionStatus.granted) {
          print('Storage permission not granted, trying manage external storage');
          // On Android 11+, we might need to request manage external storage
          final manageStatus = await Permission.manageExternalStorage.request();
          if (manageStatus != PermissionStatus.granted) {
            print('Manage external storage permission also not granted');
            // We'll continue anyway but downloads might fail
          } else {
            print('Manage external storage permissions granted');
          }
        } else {
          print('Storage permissions granted');
        }
      }
      
      // Set default download path
      final defaultPath = await _getDefaultDownloadPath();
      await DatabaseAppSettings.setDownloadPath(defaultPath);
      print('Default download path set to: $defaultPath');
    } catch (e, stackTrace) {
      final errorDetails = {
        'type': 'DownloadPathSetup',
        'message': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
        'stackTrace': stackTrace.toString(),
      };
      _startupErrors.add(errorDetails);
      print('Error setting up default download path: $e');
      await _reportErrorToAndroid('Download path setup error: $e');
    }
  }
  
  /// Get default download path based on platform
  Future<String> _getDefaultDownloadPath() async {
    if (Platform.isAndroid) {
      // Use the standard Android download path
      final path = '/storage/emulated/0/youtube_downloader';
      // Ensure the directory exists
      final directory = Directory(path);
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }
      return path;
    } else {
      // For other platforms, use documents directory
      final directory = await getApplicationDocumentsDirectory();
      final downloadPath = '${directory.path}/youtube_downloader';
      final downloadDir = Directory(downloadPath);
      if (!await downloadDir.exists()) {
        await downloadDir.create(recursive: true);
      }
      return downloadPath;
    }
  }

  void _onYouTubeUrlDetected(String url) {
    // Check if auto-download is enabled
    final settings = ref.read(settingsProvider);
    if (settings.autoDownloadEnabled && settings.lastDownloadChoice != null) {
      // Auto-download with last choice
      _handleAutoDownload(url, settings.lastDownloadChoice!);
    } else {
      // Show overlay for clipboard URL
      _showOverlay(url);
    }
  }

  void _onYouTubeUrlShared(String url) {
    // Check if auto-download is enabled
    final settings = ref.read(settingsProvider);
    if (settings.autoDownloadEnabled && settings.lastDownloadChoice != null) {
      // Auto-download with last choice
      _handleAutoDownload(url, settings.lastDownloadChoice!);
    } else {
      // Show overlay for shared URL
      _showOverlay(url);
    }
  }

  void _handleAutoDownload(String url, String format) {
    // Show a toast notification
    _clipboardDetector.showToast('Auto-downloading in $format format...');
    
    // Start the download in the background
    _startAutoDownload(url, format);
  }
  
  Future<void> _startAutoDownload(String url, String format) async {
    try {
      // Start the auto-download
      await _autoDownloadService.autoDownloadVideo(url, format, ref);
      
      // Show success notification
      _clipboardDetector.showToast('Download started successfully');
    } catch (e) {
      _clipboardDetector.showToast('Failed to start download: $e');
      _addError('AutoDownload', e.toString());
    }
  }

  void _showOverlay(String url) {
    // Remove any existing overlay
    _removeOverlay();
    
    // For now, we'll use mock data for the overlay
    // In a real implementation, you would fetch actual video info
    final videoInfo = {
      'id': 'demo',
      'title': 'Demo Video Title',
      'thumbnailUrl': 'https://i.ytimg.com/vi/dQw4w9WgXcQ/hqdefault.jpg',
      'duration': Duration(minutes: 3, seconds: 32),
      'formats': [],
    };
    
    // Create overlay entry
    _overlayEntry = OverlayEntry(
      builder: (context) => YouTubeOverlay(
        videoInfo: videoInfo,
        onDismiss: _removeOverlay,
        onDownload: _handleDownload,
      ),
    );
    
    // Insert overlay
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _handleDownload(String format) {
    // Handle the download based on format selection
    _clipboardDetector.showToast('Downloading in $format format...');
  }
  
  /// Manually copy all errors to clipboard for debugging
  void _manuallyCopyErrors() {
    _copyErrorsToClipboard().then((_) {
      _clipboardDetector.showToast('Errors copied to clipboard');
    }).catchError((e) {
      _clipboardDetector.showToast('Failed to copy errors: $e');
      _addError('ManualCopy', e.toString());
    });
  }
  
  /// Handle method calls from other parts of the app
  Future<dynamic> _handleErrorMethodCall(MethodCall call) async {
    switch (call.method) {
      case 'copyErrorsToClipboard':
        _manuallyCopyErrors();
        return true;
      case 'getErrorCount':
        return _startupErrors.length + _runtimeErrors.length;
      case 'getErrors':
        final allErrors = [..._startupErrors, ..._runtimeErrors];
        return allErrors;
      default:
        throw MissingPluginException('Method not implemented: ${call.method}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = ref.watch(settingsProvider).isDarkMode;
    
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'YouTube Downloader',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: HomeScreen(),
    );
  }
}