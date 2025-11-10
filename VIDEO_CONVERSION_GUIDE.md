# Video Conversion Guide for Web

## THE PROBLEM
Your `shutterstock.mov` video **DOES NOT WORK** in Chrome browsers because:
- `.mov` (QuickTime) format has limited browser support
- Chrome prefers `.mp4`, `.webm`, or `.ogg` formats

## THE SOLUTION: Convert to MP4

### Option 1: Online Converter (EASIEST - 2 minutes)
1. Go to: **https://cloudconvert.com/mov-to-mp4**
2. Upload: `assets/videos/shutterstock.mov`
3. Click "Convert"
4. Download the `.mp4` file
5. Save it as `assets/videos/shutterstock.mp4`
6. You're done!

### Option 2: Use VLC Media Player (FREE)
1. Download VLC: https://www.videolan.org/
2. Open VLC
3. Media → Convert/Save
4. Add your `shutterstock.mov` file
5. Click "Convert/Save"
6. Choose Profile: "Video - H.264 + MP3 (MP4)"
7. Save as `shutterstock.mp4`

### Option 3: FFmpeg Command Line
```bash
ffmpeg -i shutterstock.mov -c:v libx264 -c:a aac shutterstock.mp4
```

## AFTER CONVERSION
Once you have `shutterstock.mp4`:
1. Place it in `assets/videos/shutterstock.mp4`
2. Update `login_screen_brand.dart` line 331:
   ```dart
   videoPath: 'assets/videos/shutterstock.mp4',  // Changed from .mov
   ```
3. The video will work IMMEDIATELY in Chrome!

## WHY MP4?
- ✅ Supported by ALL browsers (Chrome, Firefox, Safari, Edge)
- ✅ Small file size
- ✅ Fast loading
- ✅ Works on mobile and desktop

**Do this conversion NOW and your video will appear instantly!** 🎬
