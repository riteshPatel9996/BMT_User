import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class BannerVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final bool autoPlay;
  final bool looping;
  final bool muted;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  const BannerVideoPlayer({
    super.key,
    required this.videoUrl,
    this.autoPlay = false,
    this.looping = false,
    this.muted = false,
    this.fit = BoxFit.cover,
    this.placeholder,
    this.errorWidget,
  });

  @override
  State<BannerVideoPlayer> createState() => _BannerVideoPlayerState();
}

class _BannerVideoPlayerState extends State<BannerVideoPlayer>
    with WidgetsBindingObserver, AutomaticKeepAliveClientMixin {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _hasError = false;
  bool _isDisposed = false;
  bool _isInitializing = false;
  bool _isPaused = false;

  @override
  bool get wantKeepAlive => false; // Changed to false to allow proper disposal

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeVideo();
  }

  void _addVideoListener() {
    _controller?.addListener(_onVideoStateChanged);
  }

  void _removeVideoListener() {
    _controller?.removeListener(_onVideoStateChanged);
  }

  void _onVideoStateChanged() {
    if (_controller == null || !_controller!.value.isInitialized) return;
    
    final isPlaying = _controller!.value.isPlaying;
    if (mounted && _isPaused != !isPlaying) {
      setState(() {
        _isPaused = !isPlaying;
      });
    }
  }

  void _handleVideoTap() {
    if (_controller == null || !_controller!.value.isInitialized) return;
    
    if (_isPaused || !_controller!.value.isPlaying) {
      _resumeVideo();
    } else {
      _pauseVideo();
    }
  }

  @override
  void didUpdateWidget(covariant BannerVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _initializeVideo();
    } else if (oldWidget.muted != widget.muted && _controller != null) {
      _controller!.setVolume(widget.muted ? 0.0 : 1.0);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _isDisposed = true;
    _pauseVideo();
    _disposeController();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_controller == null || !_controller!.value.isInitialized) return;
    
    if (state == AppLifecycleState.paused || 
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      _pauseVideo();
    } else if (state == AppLifecycleState.resumed && widget.autoPlay && !_isPaused) {
      _resumeVideo();
    }
  }

  void _pauseVideo() {
    if (_controller != null && 
        _controller!.value.isInitialized && 
        _controller!.value.isPlaying) {
      _controller!.pause();
      _isPaused = true;
    }
  }

  void _resumeVideo() {
    if (_controller != null && 
        _controller!.value.isInitialized && 
        !_controller!.value.isPlaying) {
      _controller!.play();
      _isPaused = false;
    }
  }

  Future<void> _disposeController() async {
    _removeVideoListener();
    final controller = _controller;
    _controller = null;
    try {
      await controller?.dispose();
    } catch (_) {}
  }

  Future<void> _initializeVideo() async {
    if (_isDisposed || _isInitializing) return;
    _isInitializing = true;
    setState(() {
      _isInitialized = false;
      _hasError = false;
    });

    try {
      await _disposeController();

      // Use cache manager to prevent repeated downloads
      final file = await DefaultCacheManager().getSingleFile(widget.videoUrl);

      if (_isDisposed || !mounted) return;

      final controller = VideoPlayerController.file(file);
      _controller = controller;

      await controller.initialize().timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw Exception('Video initialization timeout'),
      );

      if (_isDisposed || !mounted) {
        await controller.dispose();
        return;
      }

      controller
        ..setLooping(widget.looping)
        ..setVolume(widget.muted ? 0.0 : 1.0);

      _addVideoListener();

      if (widget.autoPlay && mounted && !_isDisposed) {
        await controller.play();
        _isPaused = false;
      } else {
        _isPaused = true;
      }

      if (mounted && !_isDisposed) {
        setState(() {
          _isInitialized = true;
          _hasError = false;
        });
      }
    } catch (e) {
      debugPrint('VideoPlayer error: $e');

      if (mounted && !_isDisposed) {
        setState(() {
          _isInitialized = false;
          _hasError = true;
        });
      }

      await _disposeController();
    } finally {
      _isInitializing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_hasError) {
      return widget.errorWidget ?? _buildDefaultErrorWidget();
    }

    if (!_isInitialized || _controller == null || !_controller!.value.isInitialized) {
      return widget.placeholder ?? _buildDefaultPlaceholder();
    }

    final aspectRatio = _controller!.value.aspectRatio.isFinite
        ? _controller!.value.aspectRatio
        : 16 / 9;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: Stack(
          fit: StackFit.expand,
          children: [
            VideoPlayer(_controller!),
            if (_isPaused || !_controller!.value.isPlaying)
              GestureDetector(
                onTap: _handleVideoTap,
                child: Container(
                  color: Colors.black.withOpacity(0.3),
                  child: Center(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(16),
                      child: const Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 48,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultPlaceholder() {
    return Container(
      color: Colors.grey[300],
      child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }

  Widget _buildDefaultErrorWidget() {
    return Container(
      color: Colors.red[200],
      child: const Center(
        child: Icon(Icons.error_outline, color: Colors.white, size: 32),
      ),
    );
  }
}
