# NearMe

NearMe is a Flutter chat app concept with account screens, conversations, a “Heart Bar” connection indicator, and timed surprise messages. The repository currently contains an incomplete app prototype; it is **not ready to build or publish**.

## Current state

- Flutter source is under `lib/` and the dependency manifest is `pubspec.yaml`.
- Android/iOS project scaffolding, Firebase configuration, localization resources, and referenced assets are not present in this checkout.
- Firebase options and generated localization resources are missing. Android/iOS project scaffolding and the assets/fonts declared in `pubspec.yaml` are also absent.
- The encryption code does not provide end-to-end encryption. It writes each message key alongside its ciphertext, and the chat preview is stored as plaintext. Do not describe user messages as end-to-end encrypted.
- Feature lists in the design notes are aspirations and are not evidence that the features work end to end.

See [Play Store release readiness](RELEASE_READINESS.md) for the concrete work required before a public release.

## Requirements

Install a Flutter SDK that satisfies the Dart and Flutter constraints in `pubspec.yaml`, plus Android Studio or the Android SDK for Android builds. Check the local toolchain with:

```sh
flutter doctor
```

## Development setup

This checkout needs its missing source/configuration and platform files restored or implemented before these commands can succeed:

```sh
flutter pub get
flutter analyze
flutter run
```

Firebase setup must use the actual Android application ID and a Firebase project configured for the authentication providers and services the app uses. Do not commit service credentials or signing keys.

## Publishing

Do not upload a release bundle until the release checklist is complete, the app has been exercised on real devices, and the privacy and data-safety declarations match its verified behavior. See [RELEASE_READINESS.md](RELEASE_READINESS.md).
