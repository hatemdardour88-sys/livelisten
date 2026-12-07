# Contributing to LiveListen

Thank you for considering a contribution.

## Before you start

- Open an issue to describe a bug or proposed feature.
- Do not upload recordings, personal information, Apple Account credentials, certificates, or provisioning profiles.
- Keep microphone use visible and user-initiated.
- Preserve the local-only recording design unless the project owner explicitly changes it.
- Explain any change to audio routing, background behavior, or recording.

## Development

1. Install Xcode and the iOS SDK on a Mac.
2. Install XcodeGen with: brew install xcodegen
3. Clone this repository.
4. Run: xcodegen generate
5. Open LiveListen.xcodeproj in Xcode.
6. Select an iPhone simulator or connected test device and build.

Test on a physical device for microphone permissions, wired/Bluetooth routes, background audio, and recording. Simulator behavior is not a substitute for testing real audio hardware.

## Pull requests

- Keep changes focused.
- Describe the user-visible behavior.
- Include build/test results and the device/iOS version used.
- Never include signing secrets or private audio samples.
