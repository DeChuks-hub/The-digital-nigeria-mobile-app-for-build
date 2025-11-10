import 'package:video_player/video_player.dart';

/// Singleton service to preload and manage the login video
class VideoPreloader {
  static final VideoPreloader _instance = VideoPreloader._internal();
  factory VideoPreloader() => _instance;
  VideoPreloader._internal();

  VideoPlayerController? _controller;
  bool _isInitialized = false;

  /// Get the preloaded controller
  VideoPlayerController? get controller => _controller;
  bool get isInitialized => _isInitialized;

  /// Preload the video during splash screen
  Future<void> preloadVideo(String videoPath) async {
    if (_controller != null) {
      return; // Already preloaded
    }

    try {
      _controller = VideoPlayerController.asset(videoPath);
      await _controller!.initialize();
      _isInitialized = true;
      _controller!.setLooping(true);
      _controller!.play();
      print('✅ Video preloaded successfully');
    } catch (e) {
      print('❌ Video preload error: $e');
      _isInitialized = false;
    }
  }

  /// Dispose the controller when app closes
  void dispose() {
    _controller?.dispose();
    _controller = null;
    _isInitialized = false;
  }
}
