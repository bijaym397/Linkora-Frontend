# linkora

Connects buyers, sellers, employers, and workers.

## REST API

The app uses the Linkora server for account registration and login, profile
updates, password changes, and marketplace listings. Start the server and
PostgreSQL database first. For the Android emulator, the app defaults to
`http://10.0.2.2:8080/api/v1` (the emulator's address for the development
computer).

Override the API URL when running on another target:

```sh
flutter run --dart-define=API_BASE_URL=http://YOUR_SERVER:8080/api/v1
```

For an iOS simulator use `http://localhost:8080/api/v1`; iOS may require a
development-only App Transport Security exception for local HTTP. For a
physical phone, use the development computer's LAN IP and ensure both devices
can reach it.
The Android cleartext-HTTP allowance is debug-only. Use HTTPS for release builds.

The current server stores listing category, title, description, price, and
availability. It does not yet store listing photos, location, subcategories,
or salary details. Firebase-backed chat, reports, and uploads are temporarily
unavailable because the REST server does not yet provide Firebase-compatible
identity or those APIs.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
