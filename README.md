# Afghanistan Voice Radio (AVR)

Flutter mobile app for Afghanistan Voice Radio.

## Platforms
- Android
- iOS (built on GitHub Actions macOS runners)

## Current prototype
- Pashto, Dari and English interface
- Responsive home screen and bottom navigation
- Live radio screen placeholder
- News, programs, podcasts and schedule sections
- Settings and low-data preference UI

## iOS cloud build
The workflow at `.github/workflows/ios-build.yml` runs on a macOS GitHub-hosted runner. It generates the iOS platform folder, resolves Flutter packages, builds an unsigned iOS release app, and uploads the `.app` bundle as a workflow artifact.

**Important:** an unsigned build is suitable for build verification and simulator-oriented testing, but cannot be installed on a physical iPhone or submitted to TestFlight. That requires Apple Developer signing credentials, a provisioning profile, and App Store Connect setup. Do not put certificates or passwords in source files; configure them as GitHub Actions secrets when ready.

## Run locally
1. Install Flutter stable.
2. Run `flutter pub get`.
3. Run `flutter run`.

## Before public release
- Confirm the official live stream URL and connect a background-capable audio player.
- Connect the approved AVR news/program API.
- Complete privacy policy, app icon, launch screen and store metadata.
- Configure Apple signing and test on real iPhone devices.
