import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_downloader_app/services/database_service.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:file_picker/file_picker.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _downloadPath = '';
  bool _pathValid = true;
  bool _isLoading = true;
  bool _permissionsGranted = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadDownloadPath();
    _checkPermissions();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadDownloadPath() async {
    final path = await DatabaseAppSettings.getDownloadPath();
    if (path.isEmpty) {
      // Use default path based on platform
      String defaultPath;
      if (Platform.isAndroid) {
        // On Android, use external storage
        try {
          final directory = await getExternalStorageDirectory();
          defaultPath = '${directory?.path ?? "/storage/emulated/0"}/Download';
        } catch (e) {
          // Fallback to internal storage
          final directory = await getApplicationDocumentsDirectory();
          defaultPath = '${directory.path}/downloads';
        }
      } else {
        // On other platforms, use documents directory
        final directory = await getApplicationDocumentsDirectory();
        defaultPath = '${directory.path}/downloads';
      }
      
      setState(() {
        _downloadPath = defaultPath;
        _isLoading = false;
      });
    } else {
      setState(() {
        _downloadPath = path;
        _isLoading = false;
      });
    }
  }

  Future<void> _checkPermissions() async {
    if (Platform.isAndroid) {
      // Check if we have storage permissions
      final status = await Permission.storage.status;
      bool hasPermission = status == PermissionStatus.granted;
      
      if (!hasPermission) {
        // On Android 11+, we might need manage external storage permission
        final manageStatus = await Permission.manageExternalStorage.status;
        hasPermission = manageStatus == PermissionStatus.granted;
      }
      
      setState(() {
        _permissionsGranted = hasPermission;
      });
    } else {
      setState(() {
        _permissionsGranted = true; // Assume permissions are granted on non-Android
      });
    }
  }

  Future<void> _requestStoragePermissions() async {
    if (Platform.isAndroid) {
      // Request storage permissions
      final status = await Permission.storage.request();
      if (status != PermissionStatus.granted) {
        // On Android 11+, we might need to request manage external storage
        final manageStatus = await Permission.manageExternalStorage.request();
        if (manageStatus != PermissionStatus.granted) {
          // Show error message
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Storage permissions are required for downloading videos')),
            );
          }
          return;
        }
      }
      
      // Update permissions status
      setState(() {
        _permissionsGranted = true;
      });
      
      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Storage permissions granted')),
        );
      }
    }
  }

  Future<void> _selectDownloadPath() async {
    try {
      if (Platform.isAndroid) {
        // On Android, we need to request permissions first
        if (!_permissionsGranted) {
          await _requestStoragePermissions();
          if (!_permissionsGranted) {
            return; // Permission not granted
          }
        }
        
        // Use file picker to select directory
        final result = await FilePicker.platform.getDirectoryPath(
          dialogTitle: 'Select Download Directory',
        );
        
        if (result != null) {
          // Validate the path
          final directory = Directory(result);
          bool exists = await directory.exists();
          bool isWritable = false;
          
          if (exists) {
            try {
              // Try to create a temporary file to check if directory is writable
              final testFile = File('${directory.path}/.test_write_access');
              await testFile.writeAsString('test');
              await testFile.delete();
              isWritable = true;
            } catch (e) {
              isWritable = false;
            }
          } else {
            // Try to create the directory
            try {
              await directory.create(recursive: true);
              isWritable = true;
            } catch (e) {
              isWritable = false;
            }
          }
          
          if (isWritable) {
            await DatabaseAppSettings.setDownloadPath(result);
            setState(() {
              _downloadPath = result;
              _pathValid = true;
            });
            
            // Show success message
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Download path updated successfully')),
              );
            }
          } else {
            setState(() {
              _pathValid = false;
            });
            
            // Show error message
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Selected path is invalid or not writable')),
              );
            }
          }
        }
      } else {
        // On non-Android platforms, show dialog to enter path manually
        await _changeDownloadPathManually();
      }
    } catch (e) {
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error selecting download path: $e')),
        );
      }
    }
  }

  Future<void> _changeDownloadPathManually() async {
    // For now, we'll show a simple dialog to enter the path
    final TextEditingController controller = TextEditingController(text: _downloadPath);
    
    final result = await showDialog<String>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Change Download Location'),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: 'Download Path',
              hintText: Platform.isAndroid ? '/storage/emulated/0/Download' : '/home/user/Downloads',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(controller.text),
              child: Text('Save'),
            ),
          ],
        );
      },
    );
    
    if (result != null) {
      // Validate the path
      final directory = Directory(result);
      bool exists = await directory.exists();
      bool isWritable = false;
      
      if (exists) {
        try {
          // Try to create a temporary file to check if directory is writable
          final testFile = File('${directory.path}/.test_write_access');
          await testFile.writeAsString('test');
          await testFile.delete();
          isWritable = true;
        } catch (e) {
          isWritable = false;
        }
      } else {
        // Try to create the directory
        try {
          await directory.create(recursive: true);
          isWritable = true;
        } catch (e) {
          isWritable = false;
        }
      }
      
      if (isWritable) {
        await DatabaseAppSettings.setDownloadPath(result);
        setState(() {
          _downloadPath = result;
          _pathValid = true;
        });
        
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Download path updated successfully')),
          );
        }
      } else {
        setState(() {
          _pathValid = false;
        });
        
        // Show error message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Invalid or inaccessible path')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Settings'),
        ),
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }
    
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings'),
      ),
      body: Scrollbar(
        controller: _scrollController,
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Download Settings',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Download Location',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Videos will be downloaded to this location, organized by type (audio/videos/others)',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _downloadPath,
                                  style: TextStyle(
                                    color: _pathValid ? null : Colors.red,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                if (!_pathValid)
                                  Text(
                                    'Path is invalid or not writable',
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: _selectDownloadPath,
                            child: Text('Change'),
                          ),
                        ],
                      ),
                      if (Platform.isAndroid && !_permissionsGranted) ...[
                        SizedBox(height: 16),
                        Container(
                          padding: EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade100,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.warning, color: Colors.orange, size: 20),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Storage permissions required for downloading to external storage',
                                  style: TextStyle(
                                    color: Colors.orange,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(height: 24),
              Text(
                'Database',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Download History',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'All downloaded videos are saved in the app database for easy access',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      SizedBox(height: 16),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: _clearDownloadHistory,
                            icon: Icon(Icons.delete),
                            label: Text('Clear History'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (Platform.isAndroid) ...[
                SizedBox(height: 24),
                Text(
                  'Permissions',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Storage Permissions',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Required to save downloaded videos to your device storage',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        SizedBox(height: 16),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: _requestStoragePermissions,
                              icon: Icon(_permissionsGranted ? Icons.check : Icons.lock_open),
                              label: Text(_permissionsGranted ? 'Granted' : 'Request Permissions'),
                            ),
                            if (_permissionsGranted)
                              Padding(
                                padding: const EdgeInsets.only(left: 8.0),
                                child: Icon(Icons.check_circle, color: Colors.green),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              SizedBox(height: 24),
              Text(
                'About',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'YouTube Downloader',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Version 1.0.0',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'A powerful YouTube video downloader with SnapTube-style functionality',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Future<void> _clearDownloadHistory() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Clear Download History'),
          content: Text('This will remove all records from the download history. '
              'This action cannot be undone. Your actual downloaded files will not be deleted.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Clear'),
            ),
          ],
        );
      },
    );
    
    if (result == true) {
      try {
        final databaseService = DatabaseService();
        await databaseService.deleteAllVideos();
        
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Download history cleared')),
          );
        }
      } catch (e) {
        // Show error message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to clear download history: $e')),
          );
        }
      }
    }
  }
}