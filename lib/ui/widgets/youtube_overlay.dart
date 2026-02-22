import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_downloader_app/providers/settings_provider.dart';

class YouTubeOverlay extends ConsumerStatefulWidget {
  final Map<String, dynamic> videoInfo;
  final VoidCallback onDismiss;
  final Function(String) onDownload;

  const YouTubeOverlay({
    Key? key,
    required this.videoInfo,
    required this.onDismiss,
    required this.onDownload,
  }) : super(key: key);

  @override
  _YouTubeOverlayState createState() => _YouTubeOverlayState();
}

class _YouTubeOverlayState extends ConsumerState<YouTubeOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    ));

    // Start the animation
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lastChoice = ref.watch(settingsProvider).lastDownloadChoice;

    return GestureDetector(
      onTap: widget.onDismiss,
      child: Material(
        color: Colors.transparent,
        child: GestureDetector(
          onTap: () {}, // Prevent dismissing when tapping on the overlay
          child: Align(
            alignment: Alignment.bottomCenter,
            child: SlideTransition(
              position: _slideAnimation,
              child: Container(
                margin: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 10,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Header with drag handle
                      Container(
                        color: Theme.of(context).dividerColor.withOpacity(0.2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 40,
                              height: 4,
                              margin: EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Content
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Thumbnail and title
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    widget.videoInfo['thumbnailUrl'],
                                    width: 80,
                                    height: 60,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    widget.videoInfo['title'],
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context).textTheme.titleMedium,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16),
                            // Quick download buttons
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () => _handleDownload('audio'),
                                    icon: Icon(Icons.audiotrack),
                                    label: Text('Audio'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Theme.of(context).colorScheme.secondary,
                                      foregroundColor: Theme.of(context).colorScheme.onSecondary,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton.icon(
                                    onPressed: () => _handleDownload('720p'),
                                    icon: Icon(Icons.video_library),
                                    label: Text('720p'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Theme.of(context).colorScheme.primary,
                                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            // Other formats button
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: () => _handleDownload('other'),
                                icon: Icon(Icons.more_horiz),
                                label: Text('Other Formats'),
                              ),
                            ),
                            SizedBox(height: 8),
                            // Auto-download option
                            if (lastChoice != null)
                              Row(
                                children: [
                                  Checkbox(
                                    value: ref.watch(settingsProvider).autoDownloadEnabled,
                                    onChanged: (value) {
                                      ref.read(settingsProvider.notifier).toggleAutoDownload();
                                    },
                                  ),
                                  Text('Auto-download with last choice (${_formatLastChoice(lastChoice)})'),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleDownload(String format) {
    // Save this choice as the last choice
    ref.read(settingsProvider.notifier).updateLastDownloadChoice(format);
    
    // Notify parent
    widget.onDownload(format);
    
    // Dismiss the overlay
    widget.onDismiss();
  }

  String _formatLastChoice(String choice) {
    switch (choice) {
      case 'audio':
        return 'Audio';
      case '720p':
        return '720p Video';
      default:
        return choice;
    }
  }
}