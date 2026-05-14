# Returns Management System — Flutter Android App

A production-ready Android app for managing parcel returns, built with Flutter and connected to your existing Google Apps Script + Google Sheets backend.

---

## Features

- **Dashboard** — Live stats, charts, recent activity
- **Parcel Management** — Full CRUD with status tracking
- **Barcode Scanner** — Real-time camera scanning using Google ML Kit
- **OCR Tracking Detection** — Detect tracking numbers from photos/images
- **History Log** — Complete audit trail of all changes
- **Statistics & Analytics** — Charts, carrier breakdown, category analysis
- **Blacklist System** — Block tracking numbers, addresses, recipients
- **Sync System** — Syncs with Google Sheets backend
- **Dark Mode** — Full dark/light theme support
- **Offline Caching** — Local cache for offline access

---

## Prerequisites

| Tool | Version | Install |
|------|---------|---------|
| Flutter SDK | 3.x | https://flutter.dev/docs/get-started/install |
| Android Studio | Latest | https://developer.android.com/studio |
| Java JDK | 11+ | Bundled with Android Studio |
| Node.js | 16+ | https://nodejs.org (for CLASP) |

---

## Quick Start

### 1. Install Flutter SDK

```bash
# macOS (Homebrew)
brew install --cask flutter

# Or download from https://flutter.dev/docs/get-started/install
flutter doctor   # verify installation
```

### 2. Clone / Open this project

```bash
cd flutter_app/returns_management
flutter pub get
```

### 3. Run on an Android device or emulator

```bash
# List available devices
flutter devices

# Run in debug mode
flutter run

# Run on a specific device
flutter run -d <device-id>
```

---

## Build APK

### Debug APK (for testing)

```bash
flutter build apk --debug
```

Output: `build/app/outputs/flutter-apk/app-debug.apk`

### Release APK (for production / distribution)

```bash
flutter build apk --release
```

Output: `build/app/outputs/flutter-apk/app-release.apk`

### Split APKs by ABI (smaller file size)

```bash
flutter build apk --split-per-abi --release
```

Outputs:
- `app-armeabi-v7a-release.apk` (32-bit ARM)
- `app-arm64-v8a-release.apk` (64-bit ARM — most modern phones)
- `app-x86_64-release.apk` (x86 emulators)

### App Bundle (for Google Play Store)

```bash
flutter build appbundle --release
```

Output: `build/app/outputs/bundle/release/app-release.aab`

---

## Signing for Release

For a production-ready APK you must sign it with your own keystore.

### Step 1: Create a keystore

```bash
keytool -genkey -v -keystore ~/my-release-key.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias my-key-alias
```

### Step 2: Create `android/key.properties`

```properties
storePassword=<your-store-password>
keyPassword=<your-key-password>
keyAlias=my-key-alias
storeFile=/path/to/my-release-key.jks
```

### Step 3: Reference it in `android/app/build.gradle`

Add above `buildTypes`:
```groovy
def keyProperties = new Properties()
def keyPropertiesFile = rootProject.file('key.properties')
if (keyPropertiesFile.exists()) {
    keyPropertiesFile.withReader('UTF-8') { reader ->
        keyProperties.load(reader)
    }
}

signingConfigs {
    release {
        keyAlias keyProperties['keyAlias']
        keyPassword keyProperties['keyPassword']
        storeFile keyProperties['storeFile'] ? file(keyProperties['storeFile']) : null
        storePassword keyProperties['storePassword']
    }
}
```

Then change `buildTypes.release.signingConfig` to `signingConfigs.release`.

---

## Install APK on Android Device

```bash
# Enable Developer Options + USB Debugging on your phone first
adb install build/app/outputs/flutter-apk/app-release.apk

# Or via wireless ADB (Android 11+)
adb pair <ip>:<port>
adb connect <ip>:<port>
adb install build/app/outputs/flutter-apk/app-release.apk
```

---

## Backend: Google Apps Script Setup

### Step 1: Set up your Google Sheet

1. Open your Google Spreadsheet
2. Go to **Extensions → Apps Script**
3. Copy all files from `clasp/src/` into your Apps Script project
4. Run `setupSheets()` once to create the required sheet structure

**Required sheets:**
- `Parcels` — Main parcel records
- `History` — Audit log
- `Blacklist` — Blocked entries

### Step 2: Deploy as Web App

1. In Apps Script: **Deploy → New deployment**
2. Type: **Web app**
3. Execute as: **Me**
4. Who has access: **Anyone** (anonymous for the mobile app)
5. Click **Deploy** and copy the Web App URL

### Step 3: Update the app URL

Edit `lib/core/constants/app_constants.dart`:

```dart
static const String appsScriptBaseUrl =
    'https://script.google.com/macros/s/YOUR_NEW_DEPLOYMENT_ID/exec';
```

> **Important:** Every time you make changes to the Apps Script code, you must create a **new deployment** (not update the existing one) for the changes to take effect. The URL changes with each new deployment.

---

## CLASP Setup (Sync Apps Script from CLI)

CLASP lets you edit Apps Script files locally and push/pull them.

### Install CLASP

```bash
npm install -g @google/clasp
clasp login
```

### Pull existing Apps Script code

```bash
cd clasp
clasp clone 1cvLG_PKWCuf1te4RAlHRZk8Vu9j9OcYdewaDmBIHZuKEqnWHxpCg6Yr3
```

### Push local changes to Apps Script

```bash
clasp push
```

### Open Apps Script in browser

```bash
clasp open
```

### Watch for changes and auto-push

```bash
clasp push --watch
```

---

## API Reference

All API calls go to the Apps Script Web App URL.

### GET Requests

```
GET /exec?action=getDashboard
GET /exec?action=getParcels&status=Pending&search=TRK123&page=1&limit=50
GET /exec?action=getParcelById&id=5
GET /exec?action=searchParcel&query=TRK123456
GET /exec?action=getHistory&page=1&limit=50
GET /exec?action=getStatistics&period=month
GET /exec?action=getBlacklist
```

### POST Requests (JSON body)

```json
// Add parcel
{ "action": "addParcel", "trackingNumber": "TRK001", "recipientName": "John", "status": "Pending" }

// Update parcel
{ "action": "updateParcel", "id": "5", "status": "Delivered" }

// Delete parcel
{ "action": "deleteParcel", "id": "5" }

// Add to blacklist
{ "action": "addBlacklist", "value": "TRK999", "type": "tracking_number", "reason": "Fraud" }

// Remove from blacklist
{ "action": "removeBlacklist", "id": "3" }

// Sync
{ "action": "syncData" }
```

### Response Format

```json
{
  "success": true,
  "data": { ... }
}
```

---

## Project Structure

```
lib/
├── core/
│   ├── constants/       # App constants, theme constants
│   ├── network/         # API client (Dio)
│   ├── storage/         # Local storage (SharedPreferences)
│   └── utils/           # Date utilities
├── data/
│   ├── models/          # Parcel, History, Blacklist, Dashboard models
│   └── repositories/    # Data access layer
└── presentation/
    ├── providers/        # AppProvider (ChangeNotifier state management)
    ├── screens/
    │   ├── dashboard/    # Dashboard screen
    │   ├── parcels/      # Parcels list, detail, add/edit
    │   ├── scanner/      # Barcode + OCR scanner
    │   ├── history/      # History log
    │   ├── statistics/   # Analytics & charts
    │   ├── blacklist/    # Blacklist management
    │   └── settings/     # App settings
    ├── theme/            # Light/dark theme definitions
    └── widgets/
        └── common/       # Reusable UI components

android/
├── app/
│   ├── build.gradle      # App-level Gradle config
│   ├── proguard-rules.pro
│   └── src/main/
│       ├── AndroidManifest.xml   # All permissions declared here
│       ├── kotlin/               # MainActivity
│       └── res/                  # Resources, styles, drawables
├── build.gradle          # Project-level Gradle
└── gradle.properties

clasp/
├── .clasp.json           # CLASP config (scriptId)
├── appsscript.json       # Apps Script manifest
└── src/
    ├── api_handlers.gs   # All REST API handlers
    └── sheet_setup.gs    # One-time sheet setup script
```

---

## Android Permissions

Declared in `AndroidManifest.xml`:

| Permission | Reason |
|-----------|--------|
| `INTERNET` | API calls to Google Apps Script |
| `ACCESS_NETWORK_STATE` | Check connectivity before requests |
| `CAMERA` | Barcode scanning + OCR photo capture |
| `READ_EXTERNAL_STORAGE` | Pick images from gallery for OCR |
| `READ_MEDIA_IMAGES` | Android 13+ gallery access |
| `VIBRATE` | Haptic feedback on scan |
| `WAKE_LOCK` | Keep screen on during scanning |

---

## Dependencies

| Package | Purpose |
|---------|---------|
| `provider` | State management |
| `dio` | HTTP client with interceptors |
| `mobile_scanner` | Real-time barcode scanning |
| `google_mlkit_text_recognition` | OCR text detection |
| `google_mlkit_barcode_scanning` | ML Kit barcode |
| `camera` | Camera access |
| `image_picker` | Gallery/camera image picker |
| `permission_handler` | Runtime permission requests |
| `fl_chart` | Charts (pie, bar, line) |
| `hive` | Local NoSQL database |
| `shared_preferences` | Key-value local storage |
| `flutter_animate` | Animations |
| `connectivity_plus` | Network state |
| `intl` | Date formatting |

---

## Troubleshooting

### "Apps Script returned HTML instead of JSON"
The Web App URL is returning the UI HTML. Make sure:
1. The deployment is set to execute as **Me** and access **Anyone**
2. You're using the **exec** URL (ends with `/exec`), not the editor URL
3. The `doGet()` and `doPost()` functions are defined in the script

### "No parcel found" after scanning
The barcode/tracking number doesn't match any record. The `searchParcel` action does an exact match. Ensure the tracking number in Google Sheets matches exactly what's on the barcode.

### Camera permission denied
Go to Android Settings → Apps → Returns Manager → Permissions → Camera → Allow.

### Build fails: "ML Kit minSdkVersion"
Make sure `minSdkVersion 21` is set in `android/app/build.gradle` (already done).

### Gradle build slow
Add to `~/.gradle/gradle.properties`:
```
org.gradle.daemon=true
org.gradle.parallel=true
org.gradle.caching=true
```

---

## Environment Variables / Configuration

All configuration is in `lib/core/constants/app_constants.dart`:

```dart
static const String appsScriptBaseUrl = 'YOUR_APPS_SCRIPT_URL';
static const int syncIntervalMinutes = 5;
static const int requestTimeoutSeconds = 30;
```

No `.env` file needed — the Apps Script URL is public (no secrets).

---

## License

MIT
