# Ashara Smart Home

A Flutter smart home application that integrates the Tuya IoT SDK for cloud-connected devices
and MQTT for local ESP32 devices. Built with Flutter Riverpod for state management and GoRouter
for navigation.

## Features

- **Tuya IoT integration** — device discovery, control (switch/brightness/color/thermostat), and pairing (Wi-Fi EZ + BLE)
- **MQTT support** — local control of ESP32/MQTT devices
- **Rooms & homes** — group devices by room and home
- **Scenes & tap-to-run** — execute multi-device actions with optional delays
- **Offline caching** — device state cached locally via shared_preferences
- **Permission handling** — location, Bluetooth, and Wi-Fi permissions for pairing
- **Riverpod state management** with optimistic UI updates for device toggles

## Tech stack

- [Flutter](https://flutter.dev) 3.10+
- [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) — state management
- [go_router](https://pub.dev/packages/go_router) — routing
- [hive](https://pub.dev/packages/hive) / [shared_preferences](https://pub.dev/packages/shared_preferences) — local storage
- [mqtt_client](https://pub.dev/packages/mqtt_client) — MQTT
- [permission_handler](https://pub.dev/packages/permission_handler) — device permissions
- [connectivity_plus](https://pub.dev/packages/connectivity_plus] — network status

## Project structure

```
smart_life_app/
  lib/
    core/           constants, errors, theme, services
    data/           datasources (Tuya channel, MQTT), repositories (impl)
    domain/         models (SmartDevice, Home, Room, Scene), repository interfaces
    presentation/   providers (Riverpod), screens, widgets
  android/          native Android project
  ios/              native iOS project
  web/              web assets
  windows/, linux/, macos/ — desktop projects
```

## Getting started

### Prerequisites

- Flutter SDK >= 3.10.0 ([install](https://docs.flutter.dev/get-started/install))
- A Tuya Cloud account with an AppKey, AppSecret, and endpoint (for Tuya devices)

### Install dependencies

```bash
cd smart_life_app
flutter pub get
```

### Configure Tuya credentials

Edit `lib/core/constants/app_constants.dart` and replace the placeholder values:

```dart
static const String tuyaAppKey = 'YOUR_TUYA_APP_KEY';
static const String tuyaAppSecret = 'YOUR_TUYA_APP_SECRET';
static const String tuyaApiEndpoint = 'https://openapi.tuyaus.com';
```

### Run the app

```bash
flutter run
```

### Run tests

```bash
flutter test
```

## Platform setup

- **Android**: minSdkVersion 21. Bluetooth/Wi-Fi pairing requires location permission.
- **iOS**: Add Bluetooth and local network usage descriptions to `Info.plist`.
- **Web**: MQTT over WebSocket is supported.

## License

MIT
