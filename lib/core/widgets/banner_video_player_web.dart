import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class BannerVideoPlayerWeb extends StatefulWidget {
  final String videoUrl;
  final bool autoPlay;
  final bool looping;
  final bool muted;
  final BoxFit fit;
  final Widget? placeholder;
  final Widget? errorWidget;

  const BannerVideoPlayerWeb({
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
  State<BannerVideoPlayerWeb> createState() => _BannerVideoPlayerWebState();
}

class _BannerVideoPlayerWebState extends State<BannerVideoPlayerWeb>
    with AutomaticKeepAliveClientMixin {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _hasError = false;
  bool _isDisposed = false;
  bool _isInitializing = false;

  @override
  bool get wantKeepAlive => false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  @override
  void didUpdateWidget(covariant BannerVideoPlayerWeb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _initializeVideo();
    } else if (oldWidget.muted != widget.muted && _controller != null) {
      _controller!.setVolume(widget.muted ? 0.0 : 1.0);
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _disposeController();
    super.dispose();
  }

  Future<void> _disposeController() async {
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

      // On web, use networkUrl directly as file-based controllers don't work
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.videoUrl),
        videoPlayerOptions: VideoPlayerOptions(mixWithOthers: true),
      );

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

      if (widget.autoPlay && mounted && !_isDisposed) {
        await controller.play();
      }

      if (mounted && !_isDisposed) {
        setState(() {
          _isInitialized = true;
          _hasError = false;
        });
      }
    } catch (e) {
      debugPrint('BannerVideoPlayerWeb error: $e');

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

    // Use a base width to calculate video dimensions for proper scaling
    const baseWidth = 1920.0;
    final videoWidth = baseWidth;
    final videoHeight = baseWidth / aspectRatio;

    // Fill the entire container with cover fit
    return SizedBox.expand(
      child: FittedBox(
        fit: widget.fit,
        alignment: Alignment.center,
        child: SizedBox(
          width: videoWidth,
          height: videoHeight,
          child: VideoPlayer(_controller!),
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

