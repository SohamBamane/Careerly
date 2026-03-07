# Careerly - Flutter App

![Careerly Banner](banner.png)

The mobile frontend for Careerly, an AI-powered career roadmap companion. Built with Flutter, it connects to the [Careerly backend](../backend/README.md) to deliver personalized career roadmaps, skill tracking, resume building, and learning resources.

## Features

- **AI Roadmap Generation** - Generate personalized career roadmaps based on your goals, skills, and timeline
- **Visual Roadmap Tree** - Interactive graph view of your learning path with stage-by-stage progression
- **Skill Progress Tracking** - Mark skills as complete and track learning hours
- **Skill Quizzes** - AI-generated quizzes to test your knowledge for each skill
- **Resume Builder** - Create and manage resumes with section-by-section editing
- **PDF Resume Export** - Export resumes as PDFs directly from the app
- **PDF Resume Import** - Upload an existing PDF resume to auto-fill your profile
- **YouTube Resources** - Curated video recommendations fetched per skill
- **Local Notifications** - Reminders and milestone alerts
- **Dark / Light Theme** - Persistent theme preference
- **JWT Authentication** - Secure login and session management

## Screenshots

<table>
  <tr>
    <td align="center"><b>Splash</b></td>
    <td align="center"><b>Login</b></td>
    <td align="center"><b>Dashboard</b></td>
    <td align="center"><b>Profile</b></td>
    <td align="center"><b>Roadmap</b></td>
    <td align="center"><b>Skill Detail</b></td>
  </tr>
  <tr>
    <td><img src="assets/screenshots/flutter_00.png" width="130"/></td>
    <td><img src="assets/screenshots/flutter_01.png" width="130"/></td>
    <td><img src="assets/screenshots/flutter_03.png" width="130"/></td>
    <td><img src="assets/screenshots/flutter_04.png" width="130"/></td>
    <td><img src="assets/screenshots/flutter_08.png" width="130"/></td>
    <td><img src="assets/screenshots/flutter_09.png" width="130"/></td>
  </tr>
  <tr>
    <td align="center"><b>Resume</b></td>
    <td align="center"><b>YouTube Resources</b></td>
    <td align="center"><b>Quiz</b></td>
    <td align="center"><b>Quiz Results</b></td>
    <td align="center"><b>Settings</b></td>
    <td align="center"></td>
  </tr>
  <tr>
    <td><img src="assets/screenshots/flutter_06.png" width="130"/></td>
    <td><img src="assets/screenshots/flutter_10.png" width="130"/></td>
    <td><img src="assets/screenshots/flutter_11.png" width="130"/></td>
    <td><img src="assets/screenshots/flutter_12.png" width="130"/></td>
    <td><img src="assets/screenshots/flutter_05.png" width="130"/></td>
    <td></td>
  </tr>
</table>

## Project Structure

```
lib/
├── main.dart                  # App entry point, auth routing
├── config.dart                # Environment config (backend host/port)
├── models/                    # Data models (User, Roadmap, Resume, etc.)
├── screens/                   # UI screens
│   ├── login_screen.dart
│   ├── dashboard_screen.dart
│   ├── roadmap_generate_screen.dart
│   ├── roadmap_tree_page.dart
│   ├── skill_detail_page.dart
│   ├── quiz_screen.dart
│   ├── resume_builder_screen.dart
│   ├── resume_preview_screen.dart
│   ├── youtube_resources_screen.dart
│   ├── notifications_screen.dart
│   ├── settings_screen.dart
│   └── user_profile_screen.dart
├── services/                  # API communication layer
│   ├── api_service.dart       # Main HTTP service
│   ├── auth_service.dart      # Token storage & session
│   ├── resume_api_service.dart
│   ├── notification_service.dart
│   └── theme_service.dart
├── theme/
│   └── app_theme.dart         # Light & dark theme definitions
└── utils/
    └── ip_detector.dart       # Local IP detection for dev
```

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.x or higher
- Dart SDK `^3.9.2`
- The [Careerly backend](../backend/README.md) running and accessible
- Android Studio / Xcode (for device deployment)

## Setup

### 1. Install dependencies

```bash
flutter pub get
```

### 2. Configure the backend connection

Copy the example environment file and set your backend host:

```bash
cp .env.example .env
```

Edit `.env`:

```env
BACKEND_HOST=192.168.x.x   # Your machine's local IP (run: ipconfig getifaddr en0)
BACKEND_PORT=8000
```

> **Android Emulator:** Use `BACKEND_HOST=10.0.2.2` to reach your host machine.
>
> **iOS Simulator:** Use `BACKEND_HOST=localhost`.
>
> **Physical device:** Use your machine's local network IP (e.g. `192.168.1.x`).

### 3. Run the app

```bash
# Debug mode
flutter run

# Specific device
flutter run -d android
flutter run -d ios
```

## Environment Variables

| Variable | Description | Example |
|---|---|---|
| `BACKEND_HOST` | IP or hostname of the backend server | `192.168.1.10` |
| `BACKEND_PORT` | Port the backend is running on | `8000` |

The `.env` file is loaded at startup via `flutter_dotenv` and registered as a Flutter asset. It is **git-ignored** — each developer creates their own from `.env.example`.

## Key Dependencies

| Package | Purpose |
|---|---|
| `graphview` | Interactive roadmap tree visualization |
| `webview_flutter` | In-app course/resource browsing |
| `http` | REST API communication |
| `shared_preferences` | Local token and settings storage |
| `flutter_dotenv` | `.env` file loading |
| `flutter_local_notifications` | Local reminders and alerts |
| `pdf` + `printing` | Resume PDF generation and export |
| `file_picker` | PDF resume import |
| `image_picker` | Profile photo selection |
| `google_fonts` | Typography |

## Building for Release

```bash
# Android APK
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS
flutter build ios --release
```

Make sure `BACKEND_HOST` in `.env` points to your production server URL before building for release.

## Supported Platforms

| Platform | Status |
|---|---|
| Android | Supported |
| iOS | Supported |
| Web | Config present |
| macOS | Config present |
| Windows | Config present |
| Linux | Config present |

## Troubleshooting

**Cannot connect to backend**
- Confirm the backend is running: `curl http://<BACKEND_HOST>:8000/api`
- Check `BACKEND_HOST` in `.env` matches your machine's current IP
- For physical Android devices, ensure both devices are on the same Wi-Fi network

**`.env` file not found error**
- Run `cp .env.example .env` and fill in your values
- Run `flutter pub get` to ensure `flutter_dotenv` is installed

**Build fails after `flutter pub get`**
- Run `flutter clean && flutter pub get`
- Ensure your Flutter SDK version matches `^3.9.2`

**Notifications not working on Android**
- Grant notification permissions in device settings
- Ensure `flutter_local_notifications` setup is complete for your Android version

## Related

- [Backend README](../backend/README.md) - API server setup, environment variables, and endpoints
