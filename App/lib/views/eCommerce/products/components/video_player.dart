import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:fishmongers/services/common/video_cache_service.dart';


class VideoPlayer extends ConsumerStatefulWidget {
  String videoUrl;
  VideoPlayer({
    super.key,
    required this.videoUrl,
  });

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _VideoCardViewState();
}

class _VideoCardViewState extends ConsumerState<VideoPlayer> {
  late VideoPlayerController _controller;
  late ChewieController _chewieController;
  bool isCompleted = false;
  bool _isVisible = false;
  bool _isInitialized = false;
  bool _isInitializing = false;

  // @override
  // void didChangeAppLifecycleState(AppLifecycleState state) {
  //   if (state == AppLifecycleState.paused) {
  //     // App is in the background, pause the audio
  //     ref.read(courseController).videoPlayerController?.pause();
  //   }
  //   if (state == AppLifecycleState.resumed) {
  //     // App is back to the foreground, resume the audio if it was playing before
  //     ref.read(courseController).videoPlayerController?.play();
  //   }
  // }

  @override
  void initState() {
    super.initState();
    // Delay initialization until visible
  }

  Future<void> _initVideoPlayer() async {
    if (_isInitializing || _isInitialized) return;
    _isInitializing = true;

    final cachedFile = await ref.read(videoCacheServiceProvider).getCachedVideoFile(widget.videoUrl);
    
    if (cachedFile != null) {
      debugPrint('🎬 [VideoPlayer] Playing from CACHE: ${cachedFile.path}');
      _controller = VideoPlayerController.file(cachedFile);
    } else {
      debugPrint('🌐 [VideoPlayer] Playing from NETWORK: ${widget.videoUrl}');
      _controller = VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      
      // Auto cache for next time
      Future.microtask(() {
        ref.read(videoCacheServiceProvider).preCacheVideo(widget.videoUrl);
      });
    }

    await _controller.initialize();
    
    if (mounted) {
      _chewieController = ChewieController(
        aspectRatio: 16.0 / 9.0,
        videoPlayerController: _controller,
        autoPlay: false,
        looping: false,
        showControls: true,
        showOptions: false,
        allowPlaybackSpeedChanging: false,
      );
      _isInitialized = true;
      _isInitializing = false;
      if (_isVisible) {
        _controller.play();
      }
      setState(() {});
    }
  }



  @override
  void dispose() {
    _controller.dispose();
    _chewieController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key('product-video-${widget.videoUrl}'),
      onVisibilityChanged: (info) {
        final visible = info.visibleFraction > 0.5;
        if (_isVisible != visible) {
          _isVisible = visible;
          if (_isVisible) {
            if (!_isInitialized) {
              _initVideoPlayer();
            } else {
              _controller.play();
            }
          } else {
            _controller.pause();
          }
        }
      },
      child: _isInitialized && _controller.value.isInitialized
          ? AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: Chewie(controller: _chewieController))
          : Container(
              color: Colors.black12,
              child: const Center(child: CircularProgressIndicator()),
            ),
    );
  }

}
