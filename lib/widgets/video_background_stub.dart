// Stub implementation for non-web platforms
void registerWebVideoView(String viewId, String webPath, bool loop, double opacity) {
  // This should never be called on mobile/desktop, but we need it for compilation
  throw UnsupportedError('Web video is not supported on this platform');
}
