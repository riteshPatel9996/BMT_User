import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cached_video_player_plus/cached_video_player_plus.dart';
import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';

@RoutePage()
class MediaViewerPage extends StatefulWidget {
  const MediaViewerPage({
    super.key,
    required this.videoUrl,
    required this.imageUrl,
  });

  final String? videoUrl;
  final String? imageUrl;

  @override
  State<MediaViewerPage> createState() => _MediaViewerPageState();
}

class _MediaViewerPageState extends State<MediaViewerPage> {
  CachedVideoPlayerPlusController? _controller;
  bool _isVideoInitialized = false;
  bool _isLoading = true;
  String? _errorMessage;
  bool _isDisposing = false;
  bool _showControls = true;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    if (_isDisposing) return;

    String videoUrl = widget.videoUrl ?? '';
    if (videoUrl.isEmpty) {
      videoUrl = 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4';
      debugPrint('MediaViewer: Using fallback test video URL');
    }

    try {
      debugPrint('MediaViewer: Initializing video with URL: $videoUrl');

      if (mounted && !_isDisposing) {
        setState(() {
          _isLoading = true;
          _errorMessage = null;
          _isVideoInitialized = false;
        });
      }

      // Dispose old controller if exists
      if (_controller != null) {
        await _controller!.dispose();
        _controller = null;
        await Future.delayed(const Duration(milliseconds: 100));
      }

      if (!mounted || _isDisposing) return;

      // Create new controller with caching
      _controller = CachedVideoPlayerPlusController.networkUrl(
        Uri.parse(videoUrl),
        invalidateCacheIfOlderThan: const Duration(days: 7),
      );

      // Add listener for play/pause state
      _controller!.addListener(_videoListener);

      await _controller!.initialize();

      if (!mounted || _isDisposing) {
        await _controller?.dispose();
        _controller = null;
        return;
      }

      _controller!.setLooping(false);

      if (mounted && !_isDisposing) {
        setState(() {
          _isVideoInitialized = true;
          _isLoading = false;
          _isPlaying = false;
        });
        debugPrint('MediaViewer: Video initialization complete');
      }
    } catch (e) {
      debugPrint('MediaViewer: Error initializing video: $e');

      if (_controller != null) {
        await _controller!.dispose();
        _controller = null;
      }

      if (mounted && !_isDisposing) {
        setState(() {
          _errorMessage = 'Failed to load video: ${e.toString()}';
          _isLoading = false;
          _isVideoInitialized = false;
        });
      }
    }
  }

  void _videoListener() {
    if (_controller != null && mounted && !_isDisposing) {
      final isPlaying = _controller!.value.isPlaying;
      if (_isPlaying != isPlaying) {
        setState(() {
          _isPlaying = isPlaying;
        });
      }
    }
  }

  void _togglePlayPause() {
    if (_controller == null || !_isVideoInitialized) return;

    setState(() {
      if (_controller!.value.isPlaying) {
        _controller!.pause();
        _isPlaying = false;
      } else {
        _controller!.play();
        _isPlaying = true;
      }
      _showControls = true;
    });

    // Hide controls after 3 seconds if playing
    if (_isPlaying) {
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted && _isPlaying) {
          setState(() => _showControls = false);
        }
      });
    }
  }

  @override
  void dispose() {
    debugPrint('MediaViewer: Starting disposal');
    _isDisposing = true;

    _controller?.removeListener(_videoListener);
    _controller?.dispose();
    _controller = null;

    super.dispose();
    debugPrint('MediaViewer: Disposal complete');
  }

  Widget _buildVideoPlayer() {
    if (_isLoading) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    if (_errorMessage != null) {
      return Container(
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, color: Colors.white, size: 50),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.white),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isDisposing ? null : _initializeVideo,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isVideoInitialized || _controller == null) {
      return Container(
        color: Colors.black,
        child: const Center(
          child: Text(
            'No video available',
            style: TextStyle(color: Colors.white),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        setState(() => _showControls = !_showControls);
        if (_showControls && _isPlaying) {
          Future.delayed(const Duration(seconds: 3), () {
            if (mounted && _isPlaying) {
              setState(() => _showControls = false);
            }
          });
        }
      },
      child: Container(
        color: Colors.black,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Video player
            Center(
              child: AspectRatio(
                aspectRatio: _controller!.value.aspectRatio,
                child: CachedVideoPlayerPlus(_controller!),
              ),
            ),

            // Play/Pause overlay
            if (_showControls)
              Container(
                color: Colors.black.withOpacity(0.3),
                child: Center(
                  child: IconButton(
                    iconSize: 64,
                    icon: Icon(
                      _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                      color: Colors.white,
                    ),
                    onPressed: _togglePlayPause,
                  ),
                ),
              ),

            // Progress bar
            if (_showControls)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.8),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  child: VideoProgressIndicator(
                    _controller!,
                    allowScrubbing: true,
                    colors: const VideoProgressColors(
                      playedColor: Colors.red,
                      bufferedColor: Colors.grey,
                      backgroundColor: Colors.white24,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageViewer() {
    return PhotoView(
      imageProvider: CachedNetworkImageProvider(widget.imageUrl!),
      minScale: PhotoViewComputedScale.contained,
      maxScale: PhotoViewComputedScale.covered * 3,
      backgroundDecoration: const BoxDecoration(color: Colors.black),
      loadingBuilder: (context, event) => const Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
      errorBuilder: (context, error, stackTrace) => const Center(
        child: Icon(Icons.error, color: Colors.white, size: 50),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasVideo = widget.videoUrl != null && widget.videoUrl!.isNotEmpty;
    final hasImage = widget.imageUrl != null && widget.imageUrl!.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Top navigation bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.8),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const Spacer(),
                ],
              ),
            ),
            // Media content
            Expanded(
              child: hasVideo
                  ? _buildVideoPlayer()
                  : hasImage
                  ? _buildImageViewer()
                  : const Center(
                child: Text(
                  'No media available',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}