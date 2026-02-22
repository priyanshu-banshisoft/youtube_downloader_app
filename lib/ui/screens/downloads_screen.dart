import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_downloader_app/providers/download_provider.dart';
import 'package:youtube_downloader_app/providers/database_provider.dart';
import 'package:youtube_downloader_app/ui/widgets/download_item_widget.dart';
import 'package:youtube_downloader_app/services/database_service.dart';
import 'package:open_file/open_file.dart';
import 'dart:io';

class DownloadsScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final downloadsAsync = ref.watch(downloadUpdatesProvider);
    final videosAsync = ref.watch(allVideosProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Downloads'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              ref.refresh(downloadUpdatesProvider);
              ref.refresh(allVideosProvider);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: downloadsAsync.when(
          data: (downloads) {
            return videosAsync.when(
              data: (videos) {
                final allItems = <Widget>[];
                
                // Add active downloads section if there are any
                if (downloads.isNotEmpty) {
                  allItems.add(
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16.0),
                      child: Text(
                        'Active Downloads',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                  );
                  
                  for (var download in downloads) {
                    allItems.add(DownloadItemWidget(task: download));
                  }
                  
                  // Add a separator
                  allItems.add(SizedBox(height: 24));
                }
                
                // Add saved videos section
                allItems.add(
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16.0),
                    child: Text(
                      'Downloaded Videos',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                );
                
                if (videos.isEmpty) {
                  allItems.add(
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.video_library, size: 48, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'No downloaded videos yet',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Downloaded videos will appear here',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                  );
                } else {
                  for (var video in videos) {
                    allItems.add(_buildVideoItem(context, ref, video));
                  }
                }
                
                return RefreshIndicator(
                  onRefresh: () async {
                    ref.refresh(downloadUpdatesProvider);
                    ref.refresh(allVideosProvider);
                  },
                  child: ListView(
                    children: allItems,
                  ),
                );
              },
              loading: () => Center(child: CircularProgressIndicator()),
              error: (error, stack) {
                print('Database error: $error');
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error, size: 48, color: Colors.red),
                      SizedBox(height: 16),
                      Text('Error loading videos'),
                      SizedBox(height: 8),
                      Text(error.toString()),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          ref.refresh(allVideosProvider);
                        },
                        child: Text('Retry'),
                      ),
                    ],
                  ),
                );
              },
            );
          },
          loading: () {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading downloads...'),
                ],
              ),
            );
          },
          error: (error, stack) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 48, color: Colors.red),
                  SizedBox(height: 16),
                  Text('Error loading downloads'),
                  SizedBox(height: 8),
                  Text(error.toString()),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      ref.refresh(downloadUpdatesProvider);
                    },
                    child: Text('Retry'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
  
  Widget _buildVideoItem(BuildContext context, WidgetRef ref, VideoInfo video) {
    return Card(
      margin: EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    video.title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(Icons.check_circle, color: Colors.green),
              ],
            ),
            SizedBox(height: 8),
            Text(
              _formatDateTime(video.downloadDate),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            SizedBox(height: 4),
            // Show format information
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getFormatColor(video.format),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                _getFormatLabel(video.format),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 12),
            // Show file size
            Text(
              'Size: ${_formatFileSize(video.fileSize)}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            SizedBox(height: 12),
            // Show file actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () {
                    _openFileLocation(context, video.filePath);
                  },
                  icon: Icon(Icons.folder, size: 16),
                  label: Text('Open Folder'),
                ),
                SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () {
                    _playVideo(context, video.filePath);
                  },
                  icon: Icon(Icons.play_arrow, size: 16),
                  label: Text('Play'),
                ),
                SizedBox(width: 8),
                IconButton(
                  icon: Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _confirmDeleteVideo(context, ref, video),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
  
  String _formatFileSize(int bytes) {
    if (bytes <= 0) return 'Unknown size';
    
    const List<String> units = ['B', 'KB', 'MB', 'GB', 'TB'];
    int unitIndex = 0;
    double size = bytes.toDouble();
    
    while (size >= 1024 && unitIndex < units.length - 1) {
      size /= 1024;
      unitIndex++;
    }
    
    // Format with appropriate decimal places
    if (size >= 100) {
      return '${size.toStringAsFixed(0)} ${units[unitIndex]}';
    } else if (size >= 10) {
      return '${size.toStringAsFixed(1)} ${units[unitIndex]}';
    } else {
      return '${size.toStringAsFixed(2)} ${units[unitIndex]}';
    }
  }
  
  // Get format label based on format string
  String _getFormatLabel(String format) {
    if (format.toLowerCase().contains('audio') || format.contains('mp3') || format.contains('aac')) {
      return 'AUDIO';
    } else if (format.toLowerCase().contains('video') || format.contains('mp4') || format.contains('webm')) {
      return 'VIDEO';
    } else {
      return format.toUpperCase();
    }
  }

  // Get color based on format type
  Color _getFormatColor(String format) {
    if (format.toLowerCase().contains('audio') || format.contains('mp3') || format.contains('aac')) {
      return Colors.orange;
    } else if (format.toLowerCase().contains('video') || format.contains('mp4') || format.contains('webm')) {
      return Colors.blue;
    } else {
      return Colors.grey;
    }
  }
  
  // Confirm and delete downloaded video
  void _confirmDeleteVideo(BuildContext context, WidgetRef ref, VideoInfo video) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Delete Video'),
          content: Text('Are you sure you want to delete "${video.title}"? This will remove it from your device.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('No'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteVideo(context, ref, video);
              },
              child: Text('Yes'),
            ),
          ],
        );
      },
    );
  }

  // Delete downloaded video
  void _deleteVideo(BuildContext context, WidgetRef ref, VideoInfo video) async {
    try {
      // Delete the file from storage
      if (video.filePath.isNotEmpty) {
        final file = File(video.filePath);
        if (await file.exists()) {
          await file.delete();
        }
      }
      
      // Delete from database
      await ref.read(deleteVideoProvider)(video.id!);
      
      // Show success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Video deleted successfully')),
        );
      }
      
      // Refresh the videos list
      ref.refresh(allVideosProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete video: $e')),
        );
      }
    }
  }
  
  // Open file location
  void _openFileLocation(BuildContext context, String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        final directory = file.parent;
        final result = await OpenFile.open(directory.path);
        if (result.type != ResultType.done) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to open folder: ${result.message}')),
            );
          }
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('File not found: $filePath')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to open folder: $e')),
        );
      }
    }
  }
  
  // Play video
  void _playVideo(BuildContext context, String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        final result = await OpenFile.open(filePath);
        if (result.type != ResultType.done) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to play video: ${result.message}')),
            );
          }
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('File not found: $filePath')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to play video: $e')),
        );
      }
    }
  }
}