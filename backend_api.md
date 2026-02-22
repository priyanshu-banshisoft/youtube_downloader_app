# YouTube Downloader Backend API

This is a simple backend API for the YouTube Downloader Flutter app. It uses yt-dlp to extract video information and provide download URLs.

## Endpoints

### Get Video Information

```
POST /api/video/info
```

**Request Body:**
```json
{
  "url": "https://www.youtube.com/watch?v=video_id"
}
```

**Response:**
```json
{
  "id": "video_id",
  "title": "Video Title",
  "thumbnailUrl": "https://i.ytimg.com/vi/video_id/hqdefault.jpg",
  "duration": 240,
  "formats": [
    {
      "quality": "720p",
      "mimeType": "mp4",
      "bitrate": 1500000,
      "url": "https://download.url/video.mp4",
      "audioQuality": "medium"
    }
  ]
}
```

### Download Video

```
POST /api/download
```

**Request Body:**
```json
{
  "url": "https://www.youtube.com/watch?v=video_id",
  "format_id": "720p"
}
```

**Response:**
```json
{
  "status": "success",
  "message": "Download started",
  "download_url": "/downloads/video_720p.mp4"
}
```

## Setup

1. Install dependencies:
   ```bash
   pip install -r backend_requirements.txt
   ```

2. Run the API:
   ```bash
   python backend_api.py
   ```

   Or use the provided script:
   ```bash
   ./run_backend.sh
   ```

3. The API will be available at `http://localhost:5000`

## Docker

You can also run the backend API using Docker:

1. Build the image:
   ```bash
   docker build -t youtube-downloader-backend .
   ```

2. Run the container:
   ```bash
   docker run -p 5000:5000 youtube-downloader-backend
   ```

   Or use docker-compose:
   ```bash
   docker-compose up
   ```

## Configuration

The API can be configured using environment variables:

- `PORT` - Port to run the API on (default: 5000)

## yt-dlp Configuration

The yt-dlp options can be modified in the `backend_api.py` file:

```python
ydl_opts = {
    'format': 'best',
    # Add more options here
}
```

Refer to the [yt-dlp documentation](https://github.com/yt-dlp/yt-dlp#usage-and-options) for available options.