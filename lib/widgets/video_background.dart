import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../services/video_preloader.dart';
import 'video_background_web.dart' if (dart.library.io) 'video_background_stub.dart';

class VideoBackground extends StatefulWidget {
  final String videoPath;
  final double opacity;
  final bool autoPlay;
  final bool loop;

  const VideoBackground({
    Key? key,
    required this.videoPath,
    this.opacity = 0.3,
    this.autoPlay = true,
    this.loop = true,
  }) : super(key: key);

  @override
  State<VideoBackground> createState() => _VideoBackgroundState();
}

class _VideoBackgroundState extends State<VideoBackground> {
  VideoPlayerController? _controller;
  bool _initialized = false;
  String? _viewId;

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _initWebVideo();
    } else {
      _initVideo();
    }
  }

  void _initWebVideo() {
    // For web, use HTML video element
    _viewId = 'video-background-${DateTime.now().millisecondsSinceEpoch}';
    
    // Convert Flutter asset path to web path
    String webPath = widget.videoPath;
    
    print('🎬 Attempting to load video for web: $webPath');
    print('⚠️  NOTE: .mov files have limited Chrome support. Consider converting to .mp4');
    
    // Register the video element using platform-specific helper
    registerWebVideoView(_viewId!, webPath, widget.loop, widget.opacity);

    setState(() {
      _initialized = true;
    });
    print('🎬 Web video widget initialized with view ID: $_viewId');
  }

  void _initVideo() {
    // 🎬 TRY TO USE PRELOADED VIDEO FIRST
    final preloader = VideoPreloader();
    if (preloader.isInitialized && preloader.controller != null) {
      setState(() {
        _controller = preloader.controller;
        _initialized = true;
      });
      print('✅ Using preloaded video controller');
      return;
    }

    // Fallback: Load video normally if not preloaded
    print('⚠️ Video not preloaded, loading now...');
    try {
      _controller = VideoPlayerController.asset(widget.videoPath)
        ..initialize().then((_) {
          if (mounted) {
            setState(() {
              _initialized = true;
            });
            if (widget.autoPlay) {
              _controller!.play();
            }
            if (widget.loop) {
              _controller!.setLooping(true);
            }
          }
        }).catchError((error) {
          print('Video initialization error: $error');
        });
    } catch (e) {
      print('Video error: $e');
    }
  }

  @override
  void dispose() {
    if (!kIsWeb) {
      // DON'T dispose if using preloaded controller
      final preloader = VideoPreloader();
      if (_controller != preloader.controller) {
        _controller?.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return Container(
        color: Colors.black,
        child: Center(
          child: CircularProgressIndicator(
            color: Color(0xFF00A651),
          ),
        ),
      );
    }

    if (kIsWeb) {
      // Use HTML video for web
      return HtmlElementView(
        viewType: _viewId!,
      );
    }

    // Use VideoPlayer for mobile/desktop
    if (_controller == null) {
      return Container(color: Colors.black);
    }

    return Opacity(
      opacity: widget.opacity,
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _controller!.value.size.width,
            height: _controller!.value.size.height,
            child: VideoPlayer(_controller!),
          ),
        ),
      ),
    );
  }
}
