# 📱 How to Run Digital Nigeria App on Samsung Galaxy S9+

## Current Status
- ✅ Flutter installed (3.24.3)
- ❌ Android SDK not installed
- ❌ Android Studio not installed

---

## Step-by-Step Setup for Samsung Galaxy S9+

### **Step 1: Install Android Studio**

1. **Download Android Studio**
   - Go to: https://developer.android.com/studio
   - Download the latest version for Windows
   - File size: ~1-2 GB

2. **Install Android Studio**
   - Run the downloaded installer
   - Choose "Standard" installation
   - It will automatically install:
     - Android SDK
     - Android SDK Platform
     - Android Virtual Device
     - Required build tools

3. **Complete Initial Setup**
   - Launch Android Studio
   - Follow the setup wizard
   - Accept all licenses when prompted

---

### **Step 2: Configure Flutter for Android**

After Android Studio installation, run these commands in PowerShell:

```powershell
# Verify Android setup
flutter doctor --android-licenses

# Accept all licenses (press 'y' for all prompts)

# Verify everything is working
flutter doctor -v
```

---

### **Step 3: Enable Developer Options on Samsung Galaxy S9+**

1. **Enable Developer Mode**
   - Open **Settings** on your phone
   - Scroll to **About phone**
   - Tap **Software information**
   - Tap **Build number** 7 times (you'll see "You are now a developer!")

2. **Enable USB Debugging**
   - Go back to **Settings**
   - Open **Developer options** (now visible)
   - Enable **USB debugging**
   - Enable **Install via USB** (if available)

3. **Connect Phone to Computer**
   - Use a good quality USB cable
   - Connect Samsung S9+ to your computer
   - On phone, tap **Allow** when prompted for USB debugging
   - Check "Always allow from this computer"

---

### **Step 4: Verify Phone Connection**

Run in PowerShell:

```powershell
# Check connected devices
flutter devices

# You should see your Samsung Galaxy S9+ listed like:
# Samsung Galaxy S9+ (mobile) • CE051...... • android-arm64 • Android 10 (API 29)
```

---

### **Step 5: Run App on Samsung Galaxy S9+**

```powershell
# Navigate to project folder
cd "C:\Users\Chu Tianfan\Documents\digitalNigeria"

# Run app on connected phone
flutter run

# OR specify device explicitly
flutter run -d <device-id>
```

---

## Quick Troubleshooting

### Phone Not Detected?

```powershell
# Kill and restart ADB server
adb kill-server
adb start-server
adb devices
```

### First Build Taking Long?
- First build on Android takes 5-10 minutes
- Downloads Gradle and dependencies
- Subsequent builds are MUCH faster (30 seconds - 2 minutes)

### Video Not Showing on Android?
- The app now has a fallback gradient background
- If video doesn't load, you'll see a green gradient
- Video works better on physical devices than emulators

---

## Alternative: Use Android Emulator (If You Don't Have Phone Nearby)

1. Open Android Studio
2. Go to **Tools** → **Device Manager**
3. Click **Create Device**
4. Select **Phone** → **Pixel 4** or similar
5. Download a system image (API 30 recommended)
6. Create and start the emulator
7. Run `flutter run` - it will automatically detect the emulator

---

## Estimated Setup Time
- **Download Android Studio**: 10-20 minutes (depends on internet)
- **Install Android Studio**: 15-30 minutes
- **Configure Flutter**: 5 minutes
- **First Build on Phone**: 5-10 minutes
- **Total**: 35-65 minutes

---

## What Happens After Setup?

Once setup is complete, running the app is simple:

```powershell
# 1. Connect phone
# 2. Run this command:
flutter run

# That's it! App will install and run on your Samsung S9+
```

---

## Need Help?

If you encounter issues:
1. Run `flutter doctor -v` and share the output
2. Check that USB cable supports data transfer (not just charging)
3. Try different USB ports
4. Restart both phone and computer if connection issues persist

---

## 🎉 Once Setup is Complete

You'll be able to:
- ✅ See the app on your Samsung Galaxy S9+ screen
- ✅ Test all features with real touch interactions
- ✅ Use camera for QR scanning
- ✅ Get real-time notifications
- ✅ Test performance on actual hardware
- ✅ Make changes and hot reload instantly (press 'r' in terminal)

