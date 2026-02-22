import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:youtube_downloader_app/ui/screens/simple_video_info_screen.dart';
import 'package:youtube_downloader_app/ui/widgets/url_input_widget.dart';
import 'package:flutter/services.dart';
import 'package:youtube_downloader_app/ui/screens/downloads_screen.dart';
import 'package:youtube_downloader_app/ui/screens/settings_screen.dart';
import 'package:youtube_downloader_app/providers/settings_provider.dart';
import 'package:youtube_downloader_app/services/binary_manager.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final String? initialUrl;

  const HomeScreen({Key? key, this.initialUrl}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;
  bool _handledInitialUrl = false;

  @override
  void initState() {
    super.initState();

    if (widget.initialUrl != null && !_handledInitialUrl) {
      _handledInitialUrl = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SimpleVideoInfoScreen(
              videoUrl: widget.initialUrl!,
            ),
          ),
        );
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    Widget currentPage;
    if (_currentIndex == 0) {
      currentPage = _buildHomeContent();
    } else {
      currentPage = DownloadsScreen();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('YouTube Downloader'),
        actions: [
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SettingsScreen()),
              );
            },
          ),
          IconButton(
            icon: Icon(ref.watch(settingsProvider).isDarkMode 
                ? Icons.light_mode 
                : Icons.dark_mode),
            onPressed: () => ref.read(settingsProvider.notifier).toggleDarkMode(),
          ),
        ],
      ),
      body: currentPage,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.download),
            label: 'Downloads',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent() => SingleChildScrollView(
    padding: const EdgeInsets.all(16.0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Download YouTube Videos',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          'Paste a YouTube URL to get started',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 32),
        UrlInputWidget(
          onUrlSubmitted: (url) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    SimpleVideoInfoScreen(videoUrl: url),
              ),
            );
          },
        ),
        const SizedBox(height: 32),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'How to use',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),

                _buildInstructionItem(
                  Icons.link,
                  'Paste a YouTube video URL in the input field above',
                ),
                const SizedBox(height: 12),

                _buildInstructionItem(
                  Icons.info,
                  'View video information and available formats',
                ),
                const SizedBox(height: 12),

                _buildInstructionItem(
                  Icons.download,
                  'Select format and download the video',
                ),
                const SizedBox(height: 12),

                _buildInstructionItem(
                  Icons.play_arrow,
                  'Play downloaded videos in the app',
                ),
                const SizedBox(height: 16),

                ElevatedButton.icon(
                  onPressed: () async {
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) => const AlertDialog(
                        content: Row(
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(width: 20),
                            Text('Running diagnostics...'),
                          ],
                        ),
                      ),
                    );

                    await BinaryManager.runDiagnostics();
                    Navigator.of(context).pop();

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Diagnostics completed. Error details copied to clipboard.',
                        ),
                      ),
                    );
                  },
                  icon: const Icon(Icons.bug_report),
                  label: const Text('Run Diagnostics'),
                ),
                const SizedBox(height: 12),

                ElevatedButton.icon(
                  onPressed: () async {
                    try {
                      const platform =
                      MethodChannel('youtube_downloader_app/errors');
                      await platform.invokeMethod('copyErrorsToClipboard');

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Errors copied to clipboard!'),
                        ),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Failed to copy errors: $e'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.content_copy),
                  label: const Text('Copy Errors to Clipboard'),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildInstructionItem(IconData icon, String text) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text),
        ),
      ],
    );
}