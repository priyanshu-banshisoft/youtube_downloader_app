import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

class UrlInputWidget extends ConsumerStatefulWidget {
  final Function(String)? onUrlSubmitted;

  const UrlInputWidget({Key? key, this.onUrlSubmitted}) : super(key: key);

  @override
  _UrlInputWidgetState createState() => _UrlInputWidgetState();
}

class _UrlInputWidgetState extends ConsumerState<UrlInputWidget> {
  final TextEditingController _controller = TextEditingController();

  bool _isLoading = false;
  bool _hasAutoFilled = false;

  @override
  void initState() {
    super.initState();
    _checkClipboard();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkClipboard();
  }

  Future<void> _checkClipboard() async {
    try {
      final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
      final content = clipboardData?.text?.trim();

      if (!_hasAutoFilled &&
          content != null &&
          content.isNotEmpty &&
          _isValidUrl(content) &&
          _controller.text.isEmpty) {
        setState(() {
          _controller.text = content;
          _hasAutoFilled = true;
        });
      }
    } catch (_) {
      // Ignore clipboard errors silently
    }
  }

  Future<void> _processUrl(String url) async {
    final trimmedUrl = url.trim();

    if (!_isValidUrl(trimmedUrl)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid YouTube URL'),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      if (widget.onUrlSubmitted != null) {
        widget.onUrlSubmitted!(trimmedUrl);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Processing URL: $trimmedUrl')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error processing URL: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  bool _isValidUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;

    return uri.host.contains('youtube.com') ||
        uri.host.contains('youtu.be');
  }

  @override
  Widget build(BuildContext context) => Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'Paste YouTube URL here',
                border: const OutlineInputBorder(),
                suffixIcon: _isLoading
                    ? const Padding(
                  padding: EdgeInsets.all(12.0),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
                    : IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _isLoading
                      ? null
                      : () => _processUrl(_controller.text),
                ),
              ),
              onSubmitted: _isLoading ? null : _processUrl,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 16),
            Text(
              'Example: https://www.youtube.com/watch?v=dQw4w9WgXcQ',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
