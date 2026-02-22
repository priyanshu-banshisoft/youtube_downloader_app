import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_downloader_app/providers/youtube_provider.dart';
import 'package:youtube_downloader_app/models/video_info.dart';
import 'package:youtube_downloader_app/models/video_format.dart';
import 'package:youtube_downloader_app/ui/widgets/video_info_widget.dart';
import 'package:youtube_downloader_app/ui/widgets/format_selector_widget.dart';

class VideoInfoScreen extends ConsumerWidget {
  final String videoUrl;

  const VideoInfoScreen({Key? key, required this.videoUrl}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videoInfoAsync = ref.watch(videoInfoProvider(videoUrl));

    return Scaffold(
      appBar: AppBar(
        title: Text('Video Information'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: videoInfoAsync.when(
          data: (videoInfo) => _VideoInfoContent(videoInfo: videoInfo),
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
                    ref.refresh(videoInfoProvider(videoUrl));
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

class _VideoInfoContent extends ConsumerWidget {
  final VideoInfo videoInfo;

  const _VideoInfoContent({required this.videoInfo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VideoInfoWidget(videoInfo: videoInfo),
          SizedBox(height: 24),
          Text(
            'Select Format',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          SizedBox(height: 16),
          // Check if we're showing mock data by looking at the URL
          if (videoInfo.formats.isNotEmpty && 
              videoInfo.formats.first.url.contains('example.com'))
            Container(
              padding: EdgeInsets.all(12),
              margin: EdgeInsets.only(bottom: 16),
              color: Colors.yellow.withOpacity(0.3),
              child: Text(
                'Showing mock data. The app is not properly connecting to YouTube.',
                style: TextStyle(color: Colors.brown),
              ),
            ),
          // Convert VideoFormat to VideoFormatDetail for the FormatSelectorWidget
          FormatSelectorWidget(
            formats: videoInfo.formats
                .map((format) => VideoFormatDetail(
                      id: '',
                      url: format.url,
                      mimeType: format.mimeType,
                      bitrate: format.bitrate,
                      quality: format.quality,
                      formatNote: null,
                      width: null,
                      height: null,
                      extension: null,
                      hasAudio: null,
                      hasVideo: null,
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}