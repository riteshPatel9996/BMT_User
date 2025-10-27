import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class CachedVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final bool autoPlay;
  final bool looping;
  final bool muted;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  const CachedVideoPlayer({
    super.key,
    required this.videoUrl,
    this.autoPlay = false,
    this.looping = false,
    this.muted = false,
    this.fit = BoxFit.contain,
    this.placeholder,
    this.errorWidget,
  });

  @override
  State<CachedVideoPlayer> createState() => _CachedVideoPlayerState();
}

class _CachedVideoPlayerState extends State<CachedVideoPlayer> with AutomaticKeepAliveClientMixin {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _hasError = false;
  bool _isDisposed = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  @override
  void dispose() {
    _isDisposed = true;
    final controller = _controller;
    _controller = null;
    controller?.dispose();
    super.dispose();
  }

  Future<void> _initializeVideo() async {
    if (_isDisposed) return;

    try {
      // Dispose existing controller before creating a new one
      final oldController = _controller;
      if (oldController != null) {
        await oldController.dispose();
      }

      // Check if we've been disposed while disposing
      if (_isDisposed || !mounted) return;

      // Create video player controller without caching
      _controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.videoUrl),
      );

      await _controller!.initialize().timeout(
        const Duration(seconds: 15),
        onTimeout: () => throw Exception('Video initialization timeout'),
      );

      if (_isDisposed || !mounted) {
        await _controller?.dispose();
        _controller = null;
        return;
      }

      _controller!.setLooping(widget.looping);
      _controller!.setVolume(widget.muted ? 0.0 : 1.0);
      if (widget.autoPlay) {
        _controller!.play();
      }

      if (mounted && !_isDisposed) {
        setState(() {
          _isInitialized = true;
          _hasError = false;
        });
      }
    } catch (e) {
      debugPrint('VideoPlayer initialization error: $e');
      
      // If there was an error during initialization, dispose the controller
      if (_controller != null && !_isDisposed) {
        try {
          await _controller?.dispose();
        } catch (_) {
          // Ignore dispose errors
        }
        _controller = null;
      }

      if (mounted && !_isDisposed) {
        setState(() {
          _hasError = true;
          _isInitialized = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_hasError) {
      return widget.errorWidget ?? _buildDefaultErrorWidget();
    }
    if (!_isInitialized || _controller == null) {
      return widget.placeholder ?? _buildDefaultPlaceholder();
    }

    return FittedBox(
      fit: widget.fit,
      child: SizedBox(
        width: _controller!.value.size.width,
        height: _controller!.value.size.height,
        child: VideoPlayer(_controller!),
      ),
    );
  }

  Widget _buildDefaultPlaceholder() {
    return Container(
      color: Colors.grey[300],
      child: const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildDefaultErrorWidget() {
    return Container(
      color: Colors.red[300],
      child: const Center(
        child: Icon(Icons.error, color: Colors.white),
      ),
    );
  }
}
