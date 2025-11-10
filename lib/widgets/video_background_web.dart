import 'dart:html' as html;
import 'dart:ui' as ui;

void registerWebVideoView(String viewId, String webPath, bool loop, double opacity) {
  // ignore: undefined_prefixed_name
  ui.platformViewRegistry.registerViewFactory(viewId, (int viewId) {
    final videoElement = html.VideoElement()
      ..src = webPath
      ..autoplay = true
      ..loop = loop
      ..muted = true
      ..controls = false
      ..preload = 'auto'
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.objectFit = 'cover'
      ..style.position = 'absolute'
      ..style.top = '0'
      ..style.left = '0'
      ..style.zIndex = '0'
      ..style.opacity = opacity.toString()
      ..setAttribute('playsinline', '')
      ..setAttribute('webkit-playsinline', '');
    
    print('🎬 HTML Video element created with src: $webPath');
    
    // Handle video events for debugging
    videoElement.onLoadedMetadata.listen((event) {
      print('📹 Video metadata loaded - Duration: ${videoElement.duration}s');
    });
    
    videoElement.onLoadedData.listen((event) {
      print('✅ HTML Video data loaded successfully');
    });
    
    videoElement.onCanPlay.listen((event) {
      print('✅ HTML Video can play');
      videoElement.play();
    });
    
    videoElement.onPlaying.listen((event) {
      print('✅ HTML Video is now PLAYING!');
    });
    
    videoElement.onError.listen((event) {
      print('❌ HTML Video ERROR - Check console for details');
      print('❌ Video format .mov may not be supported in Chrome');
      print('❌ Please convert video to .mp4 format');
    });
    
    // Try to play immediately
    var playPromise = videoElement.play();
    if (playPromise != null) {
      playPromise.then((_) {
        print('✅ Video play() promise resolved');
      }).catchError((error) {
        print('❌ Video play() promise rejected: $error');
      });
    }
    
    return videoElement;
  });
}
