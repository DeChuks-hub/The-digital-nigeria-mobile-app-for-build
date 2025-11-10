# 📱 Best Practices for Displaying Logos in Mobile Apps

## ✅ Asset Management Best Practices

### 1. **Directory Structure**
```
assets/
  images/
    logo.png                 # Main app logo
    sponsors/
      sponsor1.png
      sponsor2.png
  icons/
    icon1.png
```

### 2. **pubspec.yaml Configuration**

**Option A: Directory-based (Recommended for many files)**
```yaml
flutter:
  assets:
    - assets/images/          # Include all files in directory
    - assets/images/sponsors/ # Include subdirectory
```

**Option B: Individual files (Better control)**
```yaml
flutter:
  assets:
    - assets/images/logo.png
    - assets/images/sponsors/sponsor1.png
    - assets/images/sponsors/sponsor2.png
```

### 3. **Referencing Assets in Code**

**IMPORTANT:** When using directory-based declaration in pubspec.yaml, **NEVER** include `assets/` in your code!

✅ **CORRECT:**
```dart
Image.asset('images/logo.png')
Image.asset('images/sponsors/nitda.png')
```

❌ **WRONG:**
```dart
Image.asset('assets/images/logo.png')  // Will cause 404 - path doubled!
```

## 🎨 Image Display Methods

### 1. **Local Assets (Best for bundled images)**

```dart
// Basic usage
Image.asset(
  'images/logo.png',
  width: 100,
  height: 100,
  fit: BoxFit.contain,
  errorBuilder: (context, error, stackTrace) {
    return Icon(Icons.broken_image);
  },
)

// With AssetImage
Container(
  decoration: BoxDecoration(
    image: DecorationImage(
      image: AssetImage('images/logo.png'),
      fit: BoxFit.cover,
    ),
  ),
)
```

### 2. **Network Images (For remote logos)**

**Basic Image.network:**
```dart
Image.network(
  'https://example.com/logo.png',
  loadingBuilder: (context, child, loadingProgress) {
    if (loadingProgress == null) return child;
    return CircularProgressIndicator(
      value: loadingProgress.expectedTotalBytes != null
          ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
          : null,
    );
  },
  errorBuilder: (context, error, stackTrace) {
    return Icon(Icons.error);
  },
)
```

**CachedNetworkImage (RECOMMENDED for production):**
```dart
// Add to pubspec.yaml: cached_network_image: ^3.3.0

CachedNetworkImage(
  imageUrl: 'https://example.com/logo.png',
  placeholder: (context, url) => CircularProgressIndicator(),
  errorWidget: (context, url, error) => Icon(Icons.error),
  fit: BoxFit.contain,
  memCacheWidth: 200,  // Optimize memory
  memCacheHeight: 200,
)
```

### 3. **Hybrid Approach (Assets + Network)**

```dart
Widget buildLogo(String imagePath, Color fallbackColor) {
  // Check if it's a network URL
  final isNetwork = imagePath.startsWith('http://') || imagePath.startsWith('https://');
  
  if (isNetwork) {
    return CachedNetworkImage(
      imageUrl: imagePath,
      width: 56,
      height: 56,
      fit: BoxFit.contain,
      placeholder: (context, url) => CircularProgressIndicator(),
      errorWidget: (context, url, error) => Icon(Icons.business, color: fallbackColor),
    );
  } else {
    // Local asset
    return Image.asset(
      imagePath,
      width: 56,
      height: 56,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Icon(Icons.business, color: fallbackColor);
      },
    );
  }
}
```

## 🚀 Performance Optimization

### 1. **Image Formats**
- **PNG**: Best for logos with transparency (use for most logos)
- **WebP**: Smaller size, good quality (Flutter supports it)
- **SVG**: Scalable, small size (use flutter_svg package)
- **JPEG**: Avoid for logos (no transparency support)

### 2. **Image Sizing**
```dart
// Specify dimensions to prevent layout shifts
Image.asset(
  'images/logo.png',
  width: 100,
  height: 100,
  cacheWidth: 200,   // Resize for memory efficiency
  cacheHeight: 200,
)
```

### 3. **Caching Network Images**
```dart
// Precache critical images
@override
void didChangeDependencies() {
  super.didChangeDependencies();
  precacheImage(AssetImage('images/logo.png'), context);
}
```

## 📐 BoxFit Options

```dart
BoxFit.contain  // Best for logos - keeps aspect ratio, fits inside
BoxFit.cover    // Fills container, may crop
BoxFit.fill     // Stretches to fill (distorts image)
BoxFit.fitWidth // Fits width, may overflow height
BoxFit.fitHeight // Fits height, may overflow width
BoxFit.none     // Original size
BoxFit.scaleDown // Like contain but never larger than original
```

## 🎯 Common Use Cases

### App Icon/Launcher
```yaml
# flutter_launcher_icons.yaml
flutter_icons:
  android: true
  ios: true
  image_path: "assets/images/app_icon.png"
  adaptive_icon_background: "#00A651"
  adaptive_icon_foreground: "assets/images/app_icon.png"
```

### Splash Screen
```html
<!-- web/index.html -->
<picture id="splash">
  <img class="center" src="splash/img/logo.png" alt="App Logo">
</picture>
```

### Login Screen Header
```dart
Image.asset(
  'images/logo.png',
  height: 80,
  fit: BoxFit.contain,
)
```

### Sponsor/Partner Carousel
```dart
// In a ListView or GridView
sponsors.map((sponsor) => 
  Image.asset(
    sponsor['logo'],
    width: 100,
    height: 100,
    fit: BoxFit.contain,
  )
).toList()
```

## 🔧 Troubleshooting

### Issue: "Asset not found" or 404 errors
**Solution:**
1. Run `flutter clean`
2. Run `flutter pub get`
3. Check asset paths don't have `assets/` prefix
4. Verify files exist in correct directory

### Issue: Images not updating
**Solution:**
1. Hot reload doesn't always update assets
2. Stop app completely and rebuild
3. Clear build cache: `flutter clean`

### Issue: Images blurry on high-DPI screens
**Solution:**
```dart
// Provide multiple resolutions
// File structure:
// images/logo.png       (1x)
// images/2.0x/logo.png  (2x)
// images/3.0x/logo.png  (3x)

Image.asset('images/logo.png')  // Flutter auto-selects resolution
```

## 📊 Summary: Which Method to Use?

| Use Case | Best Method | Why |
|----------|-------------|-----|
| App bundled logos | `Image.asset()` | Fast, no network needed |
| User avatars | `CachedNetworkImage` | Caching, efficient |
| API-provided images | `CachedNetworkImage` | Dynamic, cached |
| SVG logos | `flutter_svg` | Scalable, small size |
| Large galleries | `cached_network_image` | Memory efficient |
| Splash screen | Native (web/splash) | Loads before Flutter |

## ✨ This Project's Solution

We use a **hybrid approach**:
- **Local assets** for official Digital Nigeria & sponsor logos (fast, always available)
- **Network images** for API-provided sponsor logos (dynamic)
- **Smart detection** checks URL format to choose appropriate loader
- **Error fallbacks** ensure UI never breaks if image fails

Path format: `'images/sponsors/logo.png'` (NO `assets/` prefix!)
