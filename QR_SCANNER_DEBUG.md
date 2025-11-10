# QR Scanner Debug Guide

## Changes Made

### 1. Enhanced QR Scanner Logging 📱

Added comprehensive debug logging to help identify why certain QR codes work and others don't.

**Location:** `lib/screens/scan_qr_screen.dart`

**What you'll see in console:**

```
═══════════════════════════════════════
🔍 QR CODE DETECTED
📱 Scanned Value: 'ABC123'
📏 Length: 6 characters
🔢 Is Numeric: false
🆔 Is UUID: false
🔐 Is Token-like: false
═══════════════════════════════════════
```

**On successful login:**
```
✅ LOGIN SUCCESSFUL!
```

**On failed login:**
```
❌ QR LOGIN FAILED!
📛 Error Message: Invalid QR code
📊 Response Data: {...}
═══════════════════════════════════════
```

### 2. Forgot Password CORS Fix 🔐

**Problem:** Browser blocks requests due to CORS policy

**Location:** `lib/services/api_service.dart`

**Added:**
- Better error messaging for CORS issues
- Debug logging to see exact request/response
- User-friendly error message when CORS blocks the request

**Error message shown:**
> "Network error: Unable to connect to the server. This might be a CORS issue on web. Please try using the mobile app or contact support."

## How to Use This Debug Info

### Testing QR Scanner

1. **Open the app and navigate to QR scanner**
2. **Open browser console (F12)** or check terminal logs
3. **Scan different QR codes** and watch the console
4. **Look for patterns:**
   - Which codes show "LOGIN SUCCESSFUL"?
   - Which codes show "LOGIN FAILED"?
   - What's the difference in length/format?

### Expected QR Code Format

Based on the API endpoint `/auth/qr-login`, the QR code likely contains:
- A unique user ID (could be numeric or UUID)
- Or a session token
- Or an encrypted string

**Watch the logs to see:**
- What format works ✅
- What format fails ❌

## Forgot Password CORS Issue

### Why It Happens

CORS (Cross-Origin Resource Sharing) errors occur when:
- Web browser blocks requests to external servers
- Backend doesn't send proper CORS headers
- Endpoint isn't configured for cross-origin requests

### The Fix (Backend Required)

The backend needs to add CORS headers to `/admin/forgot-password`:

**In Laravel backend:**
```php
// In app/Http/Middleware/Cors.php or config/cors.php
'paths' => [
    'api/*',
    'admin/*',  // ✅ Make sure this is included
],
```

### Workarounds

**Option 1: Use Mobile App** 
- CORS only affects web browsers
- Mobile apps (Android/iOS) don't have CORS restrictions
- Forgot password will work fine on mobile

**Option 2: Contact Backend Team**
- Ask them to enable CORS for `/api/v1/admin/forgot-password`
- Should be a simple config change

**Option 3: Use Different Endpoint**
- If `/auth/forgot-password` exists and has CORS enabled
- Change endpoint in `lib/config/api_config.dart`

## Next Steps

### For QR Scanner Issue:

1. **Test with actual user QR codes** from the system
2. **Check console logs** to see what format is being scanned
3. **Compare successful vs failed codes**
4. **Share logs with me** so we can identify the pattern

### For Forgot Password:

1. **Test on mobile app** (should work)
2. **If web is required:**
   - Contact backend team to enable CORS
   - Or use a proxy server
   - Or implement server-side forgot password handling

## Questions to Answer

When you test the QR scanner, try to answer:

1. **What format are the "correct" QR codes?**
   - Are they numeric (e.g., "12345")?
   - Are they UUIDs (e.g., "a1b2c3d4-...")?
   - Are they long tokens?

2. **What format are the "wrong" QR codes that DO scan?**
   - Are they random codes from other sources?
   - Are they URLs?
   - Are they plain text?

3. **Is there a pattern?**
   - Does the scanner prefer shorter codes?
   - Does it scan random barcodes instead of user QR codes?

## Contact Support

If issues persist:
- Share console logs with detailed QR scan attempts
- Confirm backend CORS configuration
- Test on both web and mobile platforms
