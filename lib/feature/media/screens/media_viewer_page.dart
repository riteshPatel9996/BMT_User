import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flick_video_player/flick_video_player.dart';
import 'package:flutter/material.dart';
import 'package:photo_view/photo_view.dart';
import 'package:video_player/video_player.dart';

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
  FlickManager? _flickManager;
  VideoPlayerController? _videoController;
  bool _isVideoInitialized = false;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    String videoUrl = widget.videoUrl ?? '';
    if (videoUrl.isEmpty) {
      videoUrl = 'https://youtu.be/KEG7b851Ric?si=FbffTOHpvT-tTVAQ';
      debugPrint('MediaViewer: Using fallback test video URL');
    }

    try {
      debugPrint('MediaViewer: Initializing video with URL: $videoUrl');
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      await _videoController?.dispose();
      _videoController = null;

      _videoController = VideoPlayerController.networkUrl(
        Uri.parse(videoUrl),
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );
      await _videoController!.initialize();

      if (mounted && _videoController != null) {
        await _flickManager?.dispose();
        _flickManager = null;
        _flickManager = FlickManager(
          videoPlayerController: _videoController!,
          autoPlay: false,
        );
        debugPrint('MediaViewer: FlickManager created successfully');

        setState(() {
          _isVideoInitialized = true;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('MediaViewer: Error initializing video: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to load video: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _flickManager?.dispose();
    _videoController?.dispose();
    super.dispose();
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
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  _initializeVideo();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isVideoInitialized || _flickManager == null || _videoController == null) {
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

    return FlickVideoPlayer(
      flickManager: _flickManager!,
    );
  }

  Widget _buildImageViewer() {
    final mq = MediaQuery.of(context);
    final targetW = (mq.size.width * mq.devicePixelRatio).round();
    final targetH = (mq.size.height * mq.devicePixelRatio).round();

    return PhotoView(
      imageProvider: ResizeImage(
        CachedNetworkImageProvider(widget.imageUrl!),
        width: targetW,
        height: targetH,
      ),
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

    debugPrint('MediaViewer: Build called - hasVideo: $hasVideo, hasImage: $hasImage');
    debugPrint('MediaViewer: Video URL: ${widget.videoUrl}');
    debugPrint('MediaViewer: Image URL: ${widget.imageUrl}');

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