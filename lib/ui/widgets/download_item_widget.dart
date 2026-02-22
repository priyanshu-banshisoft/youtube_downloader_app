import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_downloader_app/models/download_task.dart';
import 'package:youtube_downloader_app/providers/download_provider.dart';
import 'package:open_file/open_file.dart';
import 'dart:io';

class DownloadItemWidget extends ConsumerStatefulWidget {
  final DownloadTask task;

  const DownloadItemWidget({Key? key, required this.task}) : super(key: key);

  @override
  _DownloadItemWidgetState createState() => _DownloadItemWidgetState();
}

class _DownloadItemWidgetState extends ConsumerState<DownloadItemWidget> {
  // Track download statistics for ETA calculation
  DateTime? _lastUpdate;
  double? _lastProgress;
  int _speed = 0; // Speed in bytes per second
  Duration _eta = Duration.zero; // Estimated time remaining
  
  @override
  void initState() {
    super.initState();
    _lastProgress = widget.task.progress;
    _lastUpdate = DateTime.now();
  }

  @override
  void didUpdateWidget(covariant DownloadItemWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Update tracking variables when task progress changes
    if (oldWidget.task.progress != widget.task.progress) {
      _calculateSpeedAndETA();
      _lastProgress = widget.task.progress;
      _lastUpdate = DateTime.now();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Calculate current speed and ETA
    _calculateSpeedAndETA();
    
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
                    widget.task.title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                _buildStatusIcon(widget.task.status),
              ],
            ),
            SizedBox(height: 8),
            Text(
              _formatDateTime(widget.task.addedTime),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            SizedBox(height: 4),
            // Show format information
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getFormatColor(widget.task.format),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                _getFormatLabel(widget.task.format),
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 12),
            LinearProgressIndicator(
              value: widget.task.progress / 100,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
            ),
            SizedBox(height: 8),
            // Progress details row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${widget.task.progress.toStringAsFixed(1)}%'),
                if (widget.task.status == DownloadStatus.downloading && _speed > 0)
                  Text(_formatSpeed(_speed)),
              ],
            ),
            SizedBox(height: 4),
            // Show ETA and file size if available
            if (widget.task.status == DownloadStatus.downloading && widget.task.progress > 0)
              Text(
                _formatETA(_eta),
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            if (widget.task.estimatedFileSizeLowerBound > 0 && widget.task.estimatedFileSizeUpperBound > 0)
              Text(
                'Size: ${_formatFileSizeRange(widget.task.estimatedFileSizeLowerBound, widget.task.estimatedFileSizeUpperBound)}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            // Show actual file size for completed downloads
            if (widget.task.status == DownloadStatus.completed && widget.task.filePath.isNotEmpty)
              FutureBuilder<int>(
                future: _getFileSize(widget.task.filePath),
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data! > 0) {
                    return Text(
                      'Actual Size: ${_formatFileSize(snapshot.data!)}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    );
                  }
                  return Container();
                },
              ),
            // Show error message if download failed
            if (widget.task.status == DownloadStatus.failed && widget.task.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(
                  'Error: ${widget.task.errorMessage}',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                ),
              ),
            SizedBox(height: 12),
            // Show file actions
            if (widget.task.status == DownloadStatus.completed && widget.task.filePath.isNotEmpty)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      _openFileLocation(widget.task.filePath);
                    },
                    icon: Icon(Icons.folder, size: 16),
                    label: Text('Open Folder'),
                  ),
                  SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () {
                      _openWithPlayer(widget.task.filePath);
                    },
                    icon: Icon(Icons.play_arrow, size: 16),
                    label: Text('Play'),
                  ),
                  SizedBox(width: 8),
                  IconButton(
                    icon: Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _confirmDelete(context),
                  ),
                ],
              )
            else
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (widget.task.status == DownloadStatus.downloading)
                    IconButton(
                      icon: Icon(Icons.pause),
                      onPressed: () => _pauseDownload(),
                    )
                  else if (widget.task.status == DownloadStatus.paused)
                    IconButton(
                      icon: Icon(Icons.play_arrow),
                      onPressed: () => _resumeDownload(),
                    ),
                  IconButton(
                    icon: Icon(Icons.stop, color: Colors.red),
                    onPressed: () => _confirmCancel(context),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIcon(DownloadStatus status) {
    switch (status) {
      case DownloadStatus.completed:
        return Icon(Icons.check_circle, color: Colors.green);
      case DownloadStatus.failed:
        return Icon(Icons.error, color: Colors.red);
      case DownloadStatus.paused:
        return Icon(Icons.pause, color: Colors.orange);
      default:
        return Icon(Icons.download, color: Colors.blue);
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatSpeed(int speed) {
    if (speed <= 0) return '';
    
    if (speed > 1024 * 1024) {
      return '${(speed / (1024 * 1024)).toStringAsFixed(1)} MB/s';
    } else if (speed > 1024) {
      return '${(speed / 1024).toStringAsFixed(1)} KB/s';
    }
    return '$speed B/s';
  }

  // Calculate current download speed and ETA
  void _calculateSpeedAndETA() {
    final now = DateTime.now();
    
    // Only calculate if we have previous progress data
    if (_lastProgress != null && _lastUpdate != null) {
      final timeDiff = now.difference(_lastUpdate!).inMilliseconds;
      final progressDiff = widget.task.progress - _lastProgress!;
      
      // Only update if there's meaningful progress difference and time difference
      if (timeDiff > 0 && progressDiff > 0) {
        // Calculate speed in bytes per second
        // We need to estimate the bytes downloaded based on progress and estimated file size
        final estimatedFileSize = (widget.task.estimatedFileSizeLowerBound + widget.task.estimatedFileSizeUpperBound) ~/ 2;
        if (estimatedFileSize > 0) {
          final bytesDownloadedDiff = (estimatedFileSize * progressDiff / 100).toInt();
          final speed = (bytesDownloadedDiff / (timeDiff / 1000)).toInt(); // Convert to bytes/sec
          
          // Smooth the speed value to avoid jitter
          _speed = (_speed * 0.7 + speed * 0.3).toInt();
          
          // Calculate ETA based on remaining bytes and current speed
          if (_speed > 0) {
            final remainingBytes = (estimatedFileSize * (100.0 - widget.task.progress) / 100).toInt();
            final etaSeconds = remainingBytes ~/ _speed;
            _eta = Duration(seconds: etaSeconds);
          }
        }
      }
    }
  }

  // Format ETA
  String _formatETA(Duration eta) {
    if (eta.inSeconds <= 0) {
      return 'ETA: Calculating...';
    }
    
    if (eta.inSeconds < 60) {
      return 'ETA: ${eta.inSeconds}s';
    } else if (eta.inSeconds < 3600) {
      final minutes = eta.inMinutes;
      final seconds = eta.inSeconds % 60;
      return 'ETA: ${minutes}m ${seconds}s';
    } else {
      final hours = eta.inHours;
      final minutes = eta.inMinutes % 60;
      return 'ETA: ${hours}h ${minutes}m';
    }
  }

  // Format file size in human readable format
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

  // Format file size as a range (e.g., ~50-69 MB)
  String _formatFileSizeRange(int lowerBound, int upperBound) {
    if (lowerBound <= 0 || upperBound <= 0) return 'Unknown size';
    
    return '~${_formatFileSize(lowerBound)}-${_formatFileSize(upperBound)}';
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

  // Get actual file size
  Future<int> _getFileSize(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        final stat = await file.stat();
        return stat.size;
      }
    } catch (e) {
      print('Error getting file size: $e');
    }
    return 0;
  }

  // Open file location - FIXED VERSION
  void _openFileLocation(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        final directory = file.parent;
        // Use the directory path instead of trying to open it directly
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
      print('Error opening file location: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to open folder: $e')),
        );
      }
    }
  }

  // Open with player
  void _openWithPlayer(String filePath) async {
    try {
      final result = await OpenFile.open(filePath);
      if (result.type != ResultType.done) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to open file: ${result.message}')),
          );
        }
      }
    } catch (e) {
      print('Error opening file with player: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to open file: $e')),
        );
      }
    }
  }

  // Pause download
  void _pauseDownload() {
    try {
      ref.read(pauseDownloadProvider)(widget.task.id);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pause download: $e')),
        );
      }
    }
  }

  // Resume download
  void _resumeDownload() {
    try {
      ref.read(resumeDownloadProvider)(widget.task.id);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to resume download: $e')),
        );
      }
    }
  }

  // Confirm and cancel download
  void _confirmCancel(BuildContext context) {
    if (context.mounted) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Cancel Download'),
            content: Text('Are you sure you want to cancel this download?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('No'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _cancelDownload();
                },
                child: Text('Yes'),
              ),
            ],
          );
        },
      );
    }
  }

  // Cancel download
  void _cancelDownload() {
    try {
      ref.read(cancelDownloadProvider)(widget.task.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Download cancelled')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to cancel download: $e')),
        );
      }
    }
  }

  // Confirm and delete downloaded file
  void _confirmDelete(BuildContext context) {
    if (context.mounted) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Delete Download'),
            content: Text('Are you sure you want to delete this downloaded file? This will remove it from your device.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('No'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _deleteDownload();
                },
                child: Text('Yes'),
              ),
            ],
          );
        },
      );
    }
  }

  // Delete downloaded file
  void _deleteDownload() async {
    try {
      // Delete the file from storage
      if (widget.task.filePath.isNotEmpty) {
        final file = File(widget.task.filePath);
        if (await file.exists()) {
          await file.delete();
        }
      }
      
      // Show success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('File deleted successfully')),
        );
      }
      
      // Refresh the downloads list
      ref.refresh(downloadUpdatesProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete file: $e')),
        );
      }
    }
  }
}