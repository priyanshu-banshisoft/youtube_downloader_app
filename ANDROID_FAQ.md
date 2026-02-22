# Android FAQ for YouTube Downloader App

## General Questions

### Q: Is this app safe to use?
A: Yes, the app is completely safe. It processes all video information directly on your device without sending any data to external servers. The app is open-source, so you can review the code to verify its safety.

### Q: Do I need an internet connection to use this app?
A: Yes, you need an internet connection to download videos from YouTube. However, the app can extract video information without downloading the actual video.

### Q: Can I download videos in the background?
A: Currently, downloads happen in the foreground. If you switch to another app, the download will pause. Background download support is planned for a future update.

## Technical Questions

### Q: How does the app work without a backend server?
A: The app uses the yt-dlp binary, which is embedded in the app itself. This binary runs directly on your device to extract video information and download videos.

### Q: What is yt-dlp?
A: yt-dlp is a popular open-source command-line program that can download videos from YouTube and many other sites. Our app uses it under the hood to provide its functionality.

### Q: Why is the app size relatively large?
A: The app includes the yt-dlp binary, which is quite large. This is necessary to provide the downloading functionality without a backend server.

### Q: Why does it take a few seconds to load video information?
A: The app needs to execute the yt-dlp binary and fetch information from YouTube, which takes some time. This is normal and happens entirely on your device.

## Permissions Questions

### Q: Why does the app need storage permissions?
A: The app needs storage permissions to save downloaded videos to your device. Without these permissions, downloads would fail.

### Q: Why does the app need internet permission?
A: The app needs internet permission to download videos from YouTube and other sites.

### Q: Does the app access my personal data?
A: No, the app only accesses the specific videos you choose to download. It does not access any personal data on your device.

## Download Questions

### Q: Where are downloaded videos saved?
A: Downloaded videos are saved in the app's private storage directory:
```
Android/data/com.example.youtube_downloader_app/files/downloads/
```

### Q: Can I change the download location?
A: Currently, videos are saved to the app's private directory. A future update will allow custom download locations.

### Q: What video formats are supported?
A: The app supports all formats that yt-dlp supports, including:
- Audio only (MP3, M4A, etc.)
- Video with audio (MP4, WebM, etc.)
- Various resolutions (360p, 720p, 1080p, etc.)

### Q: Can I resume interrupted downloads?
A: Currently, interrupted downloads need to be restarted. Resume support is planned for a future update.

## Troubleshooting Questions

### Q: The app crashes when I try to download a video
A: Try the following solutions:
1. Restart the app
2. Check that you have enough storage space
3. Ensure you have a stable internet connection
4. Update to the latest version of the app

### Q: Video information doesn't load
A: Try these solutions:
1. Check your internet connection
2. Verify the YouTube URL is correct
3. Restart the app
4. Clear the app's cache in Settings > Apps > YouTube Downloader

### Q: Download fails with an error
A: Try these solutions:
1. Check your internet connection
2. Verify storage permissions are granted
3. Ensure you have enough storage space
4. Try downloading a different video

### Q: The app says "yt-dlp binary not working"
A: This usually happens if the binary wasn't properly extracted. Try:
1. Force stopping the app
2. Clearing the app's data in Settings > Apps > YouTube Downloader
3. Reinstalling the app

### Q: Why can't I download certain videos?
A: Some videos may have restrictions that prevent downloading, such as:
- Age-restricted content
- Copyright restrictions
- Live streams (not yet finished)
- Region-restricted content

## Feature Requests

### Q: Will you add support for other sites?
A: The app already supports all sites that yt-dlp supports, which includes hundreds of sites beyond YouTube. If a specific site isn't working, please report it as a bug.

### Q: Will you add playlist download support?
A: Playlist download support is planned for a future update.

### Q: Will you add video conversion features?
A: Video conversion features are being considered for future updates.

### Q: Will you add a browser to search for videos?
A: A built-in browser is not currently planned, but we may add search functionality in the future.

## Legal Questions

### Q: Is downloading YouTube videos legal?
A: This depends on your jurisdiction and how you use the downloaded videos. In many places:
- Downloading videos for personal use is legal
- Distributing copyrighted content without permission is illegal
- Using content in ways that violate YouTube's Terms of Service may be illegal
We recommend checking your local laws and YouTube's Terms of Service.

### Q: Does this app violate YouTube's Terms of Service?
A: YouTube's Terms of Service prohibit downloading videos. This app technically allows you to do so. However:
- The app does not circumvent any technical protection measures
- The app does not violate any laws in most jurisdictions
- You are responsible for how you use the app
We recommend using the app responsibly and in accordance with applicable laws.

## Performance Questions

### Q: Why does my device get warm during downloads?
A: Video downloading is a CPU-intensive process, which can cause your device to warm up. This is normal. If your device gets too warm:
1. Pause the download
2. Let your device cool down
3. Resume the download later

### Q: Why does the app drain my battery?
A: Downloading videos requires significant processing power, which drains the battery. To conserve battery:
1. Download videos when charging
2. Lower screen brightness
3. Close other apps while downloading

### Q: Can I limit download speed to save data?
A: Currently, there's no option to limit download speed. This feature may be added in a future update.

## Update Questions

### Q: How do I update the app?
A: Updates are distributed through the same channel you downloaded the app from (Google Play Store, F-Droid, or direct APK).

### Q: How often is the app updated?
A: The app is updated regularly with bug fixes, performance improvements, and new features. Major updates are typically released every few months.

### Q: Will I lose my downloads if I update the app?
A: No, your downloads are stored in the app's private directory and will not be affected by updates.

## Privacy Questions

### Q: Does the app collect any data?
A: No, the app does not collect any personal data. All processing happens locally on your device.

### Q: Does the app contain ads?
A: No, the app is completely free of ads.

### Q: Does the app use analytics?
A: No, the app does not use any analytics or tracking services.

## Support Questions

### Q: How do I get help with an issue?
A: You can:
1. Check this FAQ for solutions
2. Submit an issue on our GitHub repository
3. Contact our support team through the app

### Q: How do I report a bug?
A: Please submit an issue on our GitHub repository with:
1. A detailed description of the problem
2. Steps to reproduce the issue
3. Your device model and Android version
4. Screenshots if applicable

### Q: How do I suggest a new feature?
A: You can submit feature requests through:
1. Our GitHub repository issues
2. Email support
3. In-app feedback form (coming soon)