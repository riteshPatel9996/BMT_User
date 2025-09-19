import 'package:flutter/material.dart';
import 'package:cached_video_player_plus/cached_video_player_plus.dart';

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
  CachedVideoPlayerPlusController? _controller;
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
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _initializeVideo() async {
    if (_isDisposed) return;

    try {
      // Dispose existing controller before creating a new one
      await _controller?.dispose();

      // Create cached video player controller - this automatically handles caching
      _controller = CachedVideoPlayerPlusController.networkUrl(
        Uri.parse(widget.videoUrl),
        invalidateCacheIfOlderThan: const Duration(days: 7),
      );

      await _controller!.initialize().timeout(
        const Duration(seconds: 15),
        onTimeout: () => throw Exception('Video initialization timeout'),
      );

      if (_isDisposed || !mounted) return;

      _controller!.setLooping(widget.looping);
      _controller!.setVolume(widget.muted ? 0.0 : 1.0);
      if (widget.autoPlay) {
        _controller!.play();
      }

      if (mounted) {
        setState(() {
          _isInitialized = true;
          _hasError = false;
        });
      }
    } catch (e) {
      debugPrint('CachedVideoPlayer initialization error: $e');
      if (mounted) {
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
        child: CachedVideoPlayerPlus(_controller!),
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
