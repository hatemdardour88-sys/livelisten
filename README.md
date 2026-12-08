# LiveListen

**LiveListen** is a free, open-source iOS audio utility created by **Hatem Dardour**.

Version 1.1 adds built-in microphone selection, a persistent recordings library, optional user-initiated transcription, and light/dark/system appearance settings.

## Features

- Live microphone monitoring with adjustable 1x–5x digital gain.
- Back/front built-in microphone source selection where iOS exposes the requested data source. Back microphone is the default.
- Bluetooth headset microphone input is not enabled; Bluetooth audio may still be used for output.
- Local recording library with playback, deletion, and Share Sheet export.
- Optional transcription started only when the user taps Transcribe. Speech permission is requested at that point, and on-device recognition is requested where supported.
- Dark, Light, and System appearance choices, saved between launches; the Home Screen icon follows the selected appearance.
- Retro-inspired monospaced interface details.

## Privacy

Recording starts only after the user presses the recording control. Record only where you have permission and respect other people's privacy. Recordings are stored in the app's Documents/Recordings directory and are not uploaded by LiveListen. Export recordings before deleting the app because local app data may be removed with it.

Speech recognition availability and whether recognition can remain on-device depend on the iOS version, language, and installed speech model. LiveListen does not automatically transcribe recordings.

## Important iOS limitations

- iOS exposes built-in microphone data sources, but the exact front/back source list depends on the iPhone model and current audio route. If the requested orientation is unavailable, the app reports that it is using the default built-in source.
- Bluetooth A2DP is output-only. Bluetooth headset microphones are deliberately not enabled as input routes.
- Recordings remain in LiveListen's app sandbox. Third-party apps do not have ordinary direct write access to the Apple Voice Memos library; use Share to export a recording.
- The app cannot guarantee uninterrupted background operation on every iOS version or route.
- Digital gain can distort audio. Use headphones and begin at a low output volume.
- iOS may display its own system alert when the app changes its Home Screen icon to match the selected appearance.

## Build

Open the repository's Actions tab and run the Build unsigned iOS IPA workflow. Download the LiveListen-IPA artifact for the unsigned app. The workflow also uploads a separate LiveListen-Preview PNG screenshot artifact from the iOS Simulator. The IPA must be signed locally before installation.

## Open source and ownership

Copyright © 2026 Hatem Dardour. LiveListen is distributed under the MIT License. The copyright notice identifies the original copyright holder; the MIT License grants everyone the rights described in LICENSE, subject to its conditions.
