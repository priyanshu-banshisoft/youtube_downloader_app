import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_downloader_app/models/video_format.dart';
import 'package:youtube_downloader_app/models/download_task.dart';
import 'package:youtube_downloader_app/providers/download_provider.dart';
import 'package:uuid/uuid.dart';

class FormatSelectorWidget extends ConsumerStatefulWidget {
  final List<VideoFormatDetail> formats;

  const FormatSelectorWidget({Key? key, required this.formats}) : super(key: key);

  @override
  _FormatSelectorWidgetState createState() => _FormatSelectorWidgetState();
}

class _FormatSelectorWidgetState extends ConsumerState<FormatSelectorWidget> {
  List<VideoFormatDetail> _sortedFormats = [];
  Map<int, List<VideoFormatDetail>> _groupedByResolution = {};
  Map<int, bool> _expandedGroups = {};
  Map<int, VideoFormatDetail> _bestFormats = {};

  @override
  void initState() {
    super.initState();
    print('DEBUG: FormatSelectorWidget initState called');
    _sortedFormats = _sortFormats(widget.formats);
    _groupFormats();
  }

  @override
  Widget build(BuildContext context) {
    print('DEBUG: FormatSelectorWidget build called');
    return Column(
      children: _buildResolutionGroups(),
    );
  }
  
  List<Widget> _buildResolutionGroups() {
    final List<Widget> widgets = [];
    
    // Add header
    widgets.add(
      Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Text(
          'Available Resolutions',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
    
    // Get resolutions and sort them (highest first)
    final resolutions = _groupedByResolution.keys.toList();
    resolutions.sort((a, b) => b.compareTo(a));
    
    for (final resolution in resolutions) {
      final formats = _groupedByResolution[resolution] ?? [];
      final isExpanded = _expandedGroups[resolution] ?? false;
      final bestFormat = _bestFormats[resolution];
      
      widgets.add(
        // This is the main container for each resolution group
        Container(
          margin: EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row - resolution name with arrow and download button
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
                ),
                child: Row(
                  children: [
                    // Expand/collapse arrow
                    IconButton(
                      icon: Icon(
                        isExpanded ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                        size: 32,
                      ),
                      onPressed: () {
                        setState(() {
                          _expandedGroups[resolution] = !isExpanded;
                        });
                      },
                    ),
                    
                    // Resolution label with format count
                    Expanded(
                      child: Text(
                        '$resolution (all codec,bit rate,etc)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    
                    // Download button for best format in this resolution
                    ElevatedButton.icon(
                      onPressed: () {
                        if (bestFormat != null) {
                          _downloadFormat(context, ref, bestFormat, true);
                        }
                      },
                      icon: Icon(Icons.download, size: 18),
                      label: Text('Download'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Expanded content - all formats for this resolution
              if (isExpanded)
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Sub-header for the detailed list
                      Text(
                        '$resolution (all codec,bit rate,etc also decent order)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[700],
                        ),
                      ),
                      SizedBox(height: 8),
                      
                      // List all formats for this resolution
                      ...formats.map((format) {
                        final isBest = bestFormat != null && format.id == bestFormat.id;
                        return Container(
                          margin: EdgeInsets.only(top: 4),
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: isBest ? Colors.green.shade50 : Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            children: [
                              // Format details
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _formatTitle(format),
                                      style: TextStyle(
                                        fontWeight: isBest ? FontWeight.bold : FontWeight.normal,
                                        color: isBest ? Colors.green.shade800 : Colors.black87,
                                      ),
                                    ),
                                    Text(
                                      '${_formatFileSize(format.bitrate ?? 0)} - ${format.mimeType ?? 'Unknown'}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isBest ? Colors.green.shade600 : Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              
                              // Download button or checkmark for best format
                              if (isBest)
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.green,
                                  size: 24,
                                )
                              else
                                IconButton(
                                  icon: Icon(Icons.download, size: 20),
                                  onPressed: () => _downloadFormat(context, ref, format, false),
                                ),
                            ],
                          ),
                        );
                      }).toList(),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );
    }
    
    return widgets;
  }
  
  /// Group formats by resolution
  void _groupFormats() {
    _groupedByResolution.clear();
    _bestFormats.clear();
    
    // Group formats by resolution
    for (final format in _sortedFormats) {
      final resolution = _parseResolution(format.quality ?? '');
      
      // Skip audio and invalid resolutions
      if (resolution <= 0) continue;
      
      // Create resolution group if it doesn't exist
      if (!_groupedByResolution.containsKey(resolution)) {
        _groupedByResolution[resolution] = [];
      }
      
      // Add format to resolution group
      _groupedByResolution[resolution]!.add(format);
    }
    
    // For each resolution, find the best format
    _groupedByResolution.forEach((resolution, formats) {
      if (formats.isNotEmpty) {
        // Sort by quality (bitrate + codec)
        formats.sort((a, b) {
          // Sort by bitrate (descending)
          final bitrateA = a.bitrate ?? 0;
          final bitrateB = b.bitrate ?? 0;
          
          if (bitrateA != bitrateB) {
            return bitrateB.compareTo(bitrateA);
          }
          
          // Then by codec quality
          final codecA = _getCodecPriority(a.mimeType ?? '');
          final codecB = _getCodecPriority(b.mimeType ?? '');
          
          return codecB.compareTo(codecA);
        });
        
        // Set the best format for this resolution
        _bestFormats[resolution] = formats.first;
      }
    });
  }
  
  /// Sort formats in descending order by quality
  List<VideoFormatDetail> _sortFormats(List<VideoFormatDetail> formats) {
    final sorted = List<VideoFormatDetail>.from(formats);
    
    sorted.sort((a, b) {
      // Sort by resolution first (higher is better)
      final resolutionA = _parseResolution(a.quality ?? '');
      final resolutionB = _parseResolution(b.quality ?? '');
      
      if (resolutionA != resolutionB) {
        return resolutionB.compareTo(resolutionA);
      }
      
      // Then by bitrate
      final bitrateA = a.bitrate ?? 0;
      final bitrateB = b.bitrate ?? 0;
      
      if (bitrateA != bitrateB) {
        return bitrateB.compareTo(bitrateA);
      }
      
      // Then by codec quality
      final codecA = _getCodecPriority(a.mimeType ?? '');
      final codecB = _getCodecPriority(b.mimeType ?? '');
      
      return codecB.compareTo(codecA);
    });
    
    return sorted;
  }
  
  /// Parse resolution from quality string
  int _parseResolution(String quality) {
    // Handle special cases
    if (quality.toLowerCase().contains('audio')) {
      return -1; // Audio should be handled separately
    }
    
    // Extract resolution number (e.g., "1080p" -> 1080)
    final RegExp resolutionRegex = RegExp(r'(\d+)p');
    final match = resolutionRegex.firstMatch(quality);
    if (match != null) {
      return int.tryParse(match.group(1) ?? '0') ?? 0;
    }
    
    return 0;
  }
  
  /// Get codec priority (higher number = better codec)
  int _getCodecPriority(String mimeType) {
    // VP9/AV1 is generally considered better than H.264
    if (mimeType.toLowerCase().contains('vp9') || 
        mimeType.toLowerCase().contains('av01') || 
        mimeType.toLowerCase().contains('av1') ||
        mimeType.toLowerCase().contains('webm')) {
      return 3; // Highest priority
    } else if (mimeType.toLowerCase().contains('h264') || 
               mimeType.toLowerCase().contains('avc') || 
               mimeType.toLowerCase().contains('mp4')) {
      return 2; // Medium priority
    }
    return 1; // Lower priority
  }
  
  String _formatTitle(VideoFormatDetail format) {
    return format.quality ?? 'Unknown';
  }

  String _formatFileSize(int? bitrate) {
    if (bitrate == null) return 'Unknown size';
    
    // Simple bitrate to file size estimation (not accurate, just for demo)
    final sizeInKb = (bitrate / 1000).round();
    if (sizeInKb > 1000) {
      return '${(sizeInKb / 1000).toStringAsFixed(1)} MB/s';
    }
    return '$sizeInKb KB/s';
  }

  Future<void> _downloadFormat(BuildContext context, WidgetRef ref, VideoFormatDetail format, bool isBest) async {
    // In a real implementation, you would:
    // 1. Get the actual download URL from your backend
    // 2. Create a DownloadTask
    // 3. Add it to the download service
    
    // Create a mock download task
    final downloadTask = DownloadTask(
      id: Uuid().v4(),
      videoId: 'demo',
      title: 'Demo Video',
      url: 'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
      filePath: '/path/to/file',
      format: format.quality ?? 'unknown',
      status: DownloadStatus.queued,
      progress: 0.0,
      speed: 0,
      addedTime: DateTime.now(),
    );
    
    try {
      // Add to download service with format specification
      await ref.read(addDownloadProvider)(downloadTask, format.quality ?? 'unknown');
      
      // Show success message
      final formatLabel = _formatTitle(format);
      final message = isBest 
          ? 'Starting download of $formatLabel (Best Quality)' 
          : 'Starting download of $formatLabel';
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          duration: Duration(seconds: 2),
        ),
      );
      
      // Navigate to downloads screen
      Navigator.popUntil(context, ModalRoute.withName('/'));
      Navigator.pushNamed(context, '/downloads');
    } catch (e) {
      // Show error message for duplicate downloads or other errors
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }
}