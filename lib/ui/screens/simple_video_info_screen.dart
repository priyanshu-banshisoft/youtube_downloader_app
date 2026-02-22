import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_downloader_app/providers/simple_youtube_provider.dart';
import 'package:youtube_downloader_app/services/simple_youtube_client_service.dart';
import 'package:youtube_downloader_app/models/download_task.dart';
import 'package:youtube_downloader_app/providers/download_provider.dart';
import 'package:uuid/uuid.dart';

// Helper class to categorize formats
class FormatCategory {
  final String name;
  final List<SimpleVideoFormat> formats;
  bool isExpanded;

  FormatCategory({
    required this.name,
    required this.formats,
    this.isExpanded = false,
  });
}

// Helper class for special formats like MP3
class SpecialFormat {
  final String name;
  final String description;
  final String formatId;

  SpecialFormat({
    required this.name,
    required this.description,
    required this.formatId,
  });
}

class SimpleVideoInfoScreen extends ConsumerWidget {
  final String videoUrl;

  const SimpleVideoInfoScreen({Key? key, required this.videoUrl}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videoInfoAsync = ref.watch(simpleVideoInfoProvider(videoUrl));

    return Scaffold(
      appBar: AppBar(
        title: Text('Video Information'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: videoInfoAsync.when(
          data: (videoInfo) => _VideoInfoContent(videoInfo: videoInfo, videoUrl: videoUrl),
          loading: () => Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error, size: 48, color: Colors.red),
                SizedBox(height: 16),
                Text('Error loading video information'),
                SizedBox(height: 8),
                Text(error.toString()),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // Retry
                    ref.refresh(simpleVideoInfoProvider(videoUrl));
                  },
                  child: Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _VideoInfoContent extends ConsumerStatefulWidget {
  final SimpleVideoInfo videoInfo;
  final String videoUrl;

  const _VideoInfoContent({required this.videoInfo, required this.videoUrl});

  @override
  _VideoInfoContentState createState() => _VideoInfoContentState();
}

class _VideoInfoContentState extends ConsumerState<_VideoInfoContent> {
  bool _isDownloading = false;
  double _downloadProgress = 0.0;
  String? _downloadedFilePath;
  
  // Format categories
  late List<FormatCategory> _formatCategories;
  // Special formats like MP3
  final List<SpecialFormat> _specialFormats = [
    SpecialFormat(
      name: 'MP3 (Audio)',
      description: 'High quality audio only',
      formatId: 'bestaudio[ext=m4a]/bestaudio/best',
    ),
  ];
  
  // Track expanded state for resolution groups
  Map<int, bool> _expandedResolutions = {};

  @override
  void initState() {
    super.initState();
    _categorizeFormats();
  }

  void _categorizeFormats() {
    // We're now grouping by resolution instead of category
    // This method is kept for compatibility but doesn't do anything
    // The grouping is now handled in the build method
  }

  Future<void> _downloadVideo(SimpleVideoFormat? format, [SpecialFormat? specialFormat]) async {
    setState(() {
      _isDownloading = true;
      _downloadProgress = 0.0;
    });

    try {
      String formatId;
      String formatName;
      
      if (specialFormat != null) {
        // Use special format (like MP3)
        formatId = specialFormat.formatId;
        formatName = specialFormat.name;
      } else if (format != null) {
        // Use regular format
        formatId = format.formatId.isNotEmpty ? format.formatId : format.quality;
        formatName = format.quality;
      } else {
        throw Exception('No format specified');
      }

      // Add download to the download service so it appears in the downloads screen
      final downloadTask = DownloadTask(
        id: Uuid().v4(),
        videoId: widget.videoInfo.id,
        title: widget.videoInfo.title,
        url: widget.videoUrl,
        filePath: '', // Will be updated after download
        format: formatName, // Add format information
        status: DownloadStatus.queued,
        progress: 0.0,
        speed: 0,
        addedTime: DateTime.now(),
        // Calculate estimated file size range based on format bitrate and video duration
        estimatedFileSizeLowerBound: _calculateEstimatedFileSizeLowerBound(format?.bitrate ?? 0),
        estimatedFileSizeUpperBound: _calculateEstimatedFileSizeUpperBound(format?.bitrate ?? 0),
      );
      
      // Add the download task to the service
      final addDownload = ref.read(addDownloadProvider);
      await addDownload(downloadTask, formatId);
      
      // Show success message
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Download started! Check the downloads screen.')),
        );
      }
    } catch (e, stackTrace) {
      // Check if the widget is still mounted before updating state
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
        
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to start download: $e')),
        );
      }
    }
  }

  /// Calculate estimated file size lower bound based on bitrate and duration
  int _calculateEstimatedFileSizeLowerBound(int bitrate) {
    if (bitrate <= 0) return 0;
    
    // Check if bitrate is in kbps (common for YouTube) and convert to bps if needed
    final bitrateInBps = bitrate < 100000 ? bitrate * 1000 : bitrate;
    
    // Calculate lower bound file size: bitrate (bps) * duration (seconds) / 8 bits per byte * 0.5
    // This accounts for compression and provides a conservative estimate
    final fileSizeBytes = ((bitrateInBps * widget.videoInfo.duration.inSeconds) ~/ 8) * 0.5;
    return fileSizeBytes.toInt();
  }

  /// Calculate estimated file size upper bound based on bitrate and duration
  int _calculateEstimatedFileSizeUpperBound(int bitrate) {
    if (bitrate <= 0) return 0;
    
    // Check if bitrate is in kbps (common for YouTube) and convert to bps if needed
    final bitrateInBps = bitrate < 100000 ? bitrate * 1000 : bitrate;
    
    // Calculate upper bound file size: bitrate (bps) * duration (seconds) / 8 bits per byte * 1.5
    // This accounts for higher quality encodings and provides a generous estimate
    final fileSizeBytes = ((bitrateInBps * widget.videoInfo.duration.inSeconds) ~/ 8) * 1.5;
    return fileSizeBytes.toInt();
  }

  /// Format file size in human readable format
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

  /// Format file size as a range (e.g., ~50-69 MB)
  String _formatFileSizeRange(int lowerBound, int upperBound) {
    if (lowerBound <= 0 || upperBound <= 0) return 'Unknown size';
    
    return '~${_formatFileSize(lowerBound.toInt())}-${_formatFileSize(upperBound.toInt())}';
  }

  /// Format bitrate in human readable format
  String _formatBitrate(int bitrate) {
    if (bitrate <= 0) return 'Unknown bitrate';
    
    if (bitrate >= 1000000) {
      return '${(bitrate / 1000000).toStringAsFixed(2)} Mbps';
    } else if (bitrate >= 1000) {
      return '${(bitrate / 1000).toStringAsFixed(1)} kbps';
    }
    return '$bitrate bps';
  }

  /// Format resolution from quality string
  String _formatResolution(SimpleVideoFormat format) {
    // Use width and height if available
    if (format.width > 0 && format.height > 0) {
      return '${format.width}×${format.height}';
    }
    
    // Try to extract resolution from quality string
    // Examples: "1080p", "720p60", "480p", "360p", "240p", "144p"
    final resolutionRegex = RegExp(r'(\d{3,4})p');
    final match = resolutionRegex.firstMatch(format.quality);
    
    if (match != null) {
      return '${match.group(1)}p';
    }
    
    // Check for common resolutions
    if (format.quality.contains('audio') || format.quality.contains('Audio')) {
      return 'Audio Only';
    }
    
    return format.quality;
  }

  /// Format FPS information
  String _formatFPS(SimpleVideoFormat format) {
    if (format.fps > 0) {
      return '${format.fps}fps';
    }
    return '';
  }

  /// Format codec information
  String _formatCodec(SimpleVideoFormat format) {
    if (format.codec.isNotEmpty) {
      // Shorten common codec names
      if (format.codec.contains('avc1')) return 'H.264';
      if (format.codec.contains('vp9')) return 'VP9';
      if (format.codec.contains('mp4a')) return 'AAC';
      if (format.codec.contains('opus')) return 'Opus';
      return format.codec;
    }
    return '';
  }

  /// Format duration
  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Video title
          Text(
            widget.videoInfo.title,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          SizedBox(height: 16),
          // Thumbnail
          if (widget.videoInfo.thumbnailUrl.isNotEmpty)
            Image.network(
              widget.videoInfo.thumbnailUrl,
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
            ),
          SizedBox(height: 16),
          // Duration
          Text('Duration: ${_formatDuration(widget.videoInfo.duration)}'),
          SizedBox(height: 24),
          // Download status
          if (_isDownloading)
            Column(
              children: [
                Text('Starting download...'),
                SizedBox(height: 8),
                LinearProgressIndicator(value: _downloadProgress / 100),
                SizedBox(height: 8),
                Text('${_downloadProgress.toStringAsFixed(1)}%'),
                SizedBox(height: 24),
              ],
            ),
          Text(
            'Available Formats (Grouped by Resolution)',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          SizedBox(height: 16),
          // Group formats by resolution with hierarchical display
          _buildResolutionGroups(context),
        ],
      ),
    );
  }
  
  /// Build hierarchical format groups by resolution
  Widget _buildResolutionGroups(BuildContext context) {
    // Group formats by resolution
    final resolutionGroups = _groupByResolution(widget.videoInfo.formats);
    
    // Sort resolutions in descending order (highest first)
    final resolutions = resolutionGroups.keys.toList();
    resolutions.sort((a, b) => b.compareTo(a));
    
    return Column(
      children: resolutions.map((resolution) {
        final formats = resolutionGroups[resolution] ?? [];
        final isExpanded = _expandedResolutions[resolution] ?? false;
        final bestFormat = _getBestFormatForResolution(formats);
        
        return Container(
          margin: EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Resolution header with download button and expand/collapse arrow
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
                          _expandedResolutions[resolution] = !isExpanded;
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
                          _downloadVideo(bestFormat);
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
                        final isBest = bestFormat != null && format.formatId == bestFormat.formatId;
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
                                      format.quality,
                                      style: TextStyle(
                                        fontWeight: isBest ? FontWeight.bold : FontWeight.normal,
                                        color: isBest ? Colors.green.shade800 : Colors.black87,
                                      ),
                                    ),
                                    Text(
                                      '${_formatBitrateAsFileSize(format.bitrate)} - ${format.mimeType}',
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
                                  onPressed: () => _downloadVideo(format),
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
        );
      }).toList(),
    );
  }
  
  /// Group formats by resolution
  Map<int, List<SimpleVideoFormat>> _groupByResolution(List<SimpleVideoFormat> formats) {
    final Map<int, List<SimpleVideoFormat>> groups = {};
    
    for (final format in formats) {
      final resolution = _parseResolution(format.quality);
      
      // Skip audio and invalid resolutions
      if (resolution <= 0) continue;
      
      // Create resolution group if it doesn't exist
      if (!groups.containsKey(resolution)) {
        groups[resolution] = [];
      }
      
      // Add format to resolution group
      groups[resolution]!.add(format);
    }
    
    return groups;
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
  
  /// Get the best format for a resolution (highest quality)
  SimpleVideoFormat? _getBestFormatForResolution(List<SimpleVideoFormat> formats) {
    if (formats.isEmpty) return null;
    
    // Sort by quality (bitrate + codec)
    final sortedFormats = List<SimpleVideoFormat>.from(formats);
    sortedFormats.sort((a, b) {
      // Sort by bitrate (descending)
      final bitrateA = a.bitrate;
      final bitrateB = b.bitrate;
      
      if (bitrateA != bitrateB) {
        return bitrateB.compareTo(bitrateA);
      }
      
      // Then by codec quality
      final codecA = _getCodecPriority(a.mimeType);
      final codecB = _getCodecPriority(b.mimeType);
      
      return codecB.compareTo(codecA);
    });
    
    return sortedFormats.first;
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
  
  /// Format bitrate as file size estimate
  String _formatBitrateAsFileSize(int bitrate) {
    if (bitrate <= 0) return 'Unknown size';
    
    // Simple bitrate to file size estimation (not accurate, just for demo)
    final sizeInKb = (bitrate / 1000).round();
    if (sizeInKb > 1000) {
      return '${(sizeInKb / 1000).toStringAsFixed(1)} MB/s';
    }
    return '$sizeInKb KB/s';
  }
  
  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'audio':
        return Colors.orange;
      case 'video':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}