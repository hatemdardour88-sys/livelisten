# LiveListen

**LiveListen** is a free, open-source iOS app for local microphone monitoring and recording, created by **Hatem Dardour**.

It is designed around a clean, dark glass-inspired interface and includes live headphone monitoring, adjustable gain, an optional iOS voice-processing mode, and recordings stored only inside the app on the iPhone.

## Features

- Live microphone monitoring through the current iPhone audio output route, including supported wired and Bluetooth headsets.
- Start and stop controls for monitoring.
- Adjustable gain from 1x to 5x, with a conservative 1x default. High gain can cause distortion and may produce unsafe listening levels; begin with low device volume.
- Optional Voice Focus using Apple's built-in voice-processing capabilities. Availability and results depend on the device and audio route; it is not a promise of studio-grade noise removal.
- Start/stop recording and local playback.
- Recordings remain in the app's private Documents directory. The app does not upload recordings or provide cloud sync.
- Audio background mode is declared for continued audio operation while locked. iOS controls background execution and route behavior, so uninterrupted operation cannot be guaranteed on every device or route.

## Privacy and responsible use

LiveListen requests microphone access and displays an in-app recording state. Audio is processed on the device. Record only where you have permission and comply with applicable laws and other people's privacy. Do not use the app to record people secretly. Recordings are stored locally in the app sandbox; deleting the app may delete those recordings.

The app is an audio utility, not a medical device or hearing-protection product. Keep headphone volume at a comfortable level. Amplification does not make quiet audio safe to listen to at high volume.

## Requirements

### To use the app

- iPhone running iOS 17.0 or later.
- Wired or Bluetooth headphones are optional; the available route is selected by iOS.
- Microphone permission.

### To build the app from this repository

- A GitHub account and access to this public repository.
- GitHub Actions (the included workflow builds on a GitHub-hosted macOS runner).
- Xcode and the iOS SDK are provided by the GitHub runner; you do not need a Mac or local Xcode for the documented GitHub Actions build.
- XcodeGen is installed automatically by the workflow.

### To install the unsigned build on Windows

- Windows 10 or 11.
- Sideloadly for Windows, downloaded from its official website.
- Apple's web installer versions of iTunes and iCloud for Windows, as required by Sideloadly for device detection. Do not use the Microsoft Store versions for this Sideloadly setup.
- A data-capable USB cable and an iPhone.
- An Apple Account for signing the app through Sideloadly. Never share your password or verification codes with the project maintainers or put credentials in this repository.

See [INSTALLATION.md](INSTALLATION.md) for the complete setup tutorial and [CREDITS.md](CREDITS.md) for software owners and acknowledgements.

## Build with GitHub Actions

1. Open the repository's **Actions** tab.
2. Select **Build unsigned iOS IPA**.
3. Choose **Run workflow**, or push a commit to the main branch to trigger a build automatically.
4. Open the completed workflow run.
5. Download the **LiveListen-IPA** artifact and extract the ZIP to obtain the unsigned IPA.

The workflow packages an unsigned app. It does not contain an Apple signing certificate or provisioning profile. Sideloadly signs the app during installation using the Apple Account you enter locally.

GitHub documents standard hosted-runner usage for public repositories as free and unlimited. See [GitHub Actions billing](https://docs.github.com/en/actions/concepts/billing-and-usage).

## Open source

LiveListen is distributed under the **MIT License**. You may use, copy, modify, merge, publish, distribute, sublicense, and sell copies of the software, subject to the conditions in [LICENSE](LICENSE). The copyright and license notice must be included in copies or substantial portions of the software.

## Author

**Hatem Dardour** — original creator.

## Important limitations

- Microphone monitoring can create feedback or loud output, especially with speakers. Use headphones and start with a low device volume.
- The 1x–5x control is digital gain, not a guarantee of clean amplification. Strong gain can clip or distort.
- Voice Focus uses Apple's system voice-processing feature. It may alter audio routing and may not be available for every route.
- A free Apple Account used for sideloading typically requires periodic re-signing. Sideloadly's automatic refresh depends on the computer, device pairing, network availability, and its own settings.
- This project is not affiliated with Apple, GitHub, XcodeGen, or Sideloadly.

## Contributing

Bug reports and improvements are welcome through GitHub Issues and Pull Requests. Please do not submit private recordings, Apple Account credentials, signing certificates, or other secrets.
