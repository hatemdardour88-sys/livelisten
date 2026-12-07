# LiveListen — setup and installation tutorial

This guide covers building LiveListen on GitHub and installing it on an iPhone from a Windows PC.

## 1. What you need

### Required for the GitHub build

- A GitHub account.
- Access to this public repository.
- Internet access.

The GitHub Actions workflow runs on a GitHub-hosted macOS runner, which supplies Xcode and the iOS SDK. GitHub currently states that standard GitHub-hosted runners are free and unlimited for public repositories. See:
- https://docs.github.com/en/actions/reference/runners/github-hosted-runners
- https://docs.github.com/en/actions/concepts/billing-and-usage

### Required on Windows for installation

- Windows 10 or Windows 11.
- An iPhone and a data-capable USB cable.
- Sideloadly for Windows from its official website.
- Apple's iTunes and iCloud for Windows desktop installers if required by Sideloadly's current device-detection instructions.
- An Apple Account for signing the app locally in Sideloadly.

You do not need Xcode on Windows. Xcode is macOS-only and is used by the GitHub runner to compile the app.

## 2. Build the unsigned IPA on GitHub

1. Open this repository on GitHub.
2. Select the Actions tab.
3. Choose Build unsigned iOS IPA.
4. Select Run workflow and confirm.
5. Wait for the workflow to finish. Open the run and check that each step succeeded.
6. Under Artifacts, download LiveListen-IPA.
7. Extract the downloaded ZIP file. It contains LiveListen-unsigned.ipa.

A push to the main branch also starts a build automatically.

## 3. Install with Sideloadly on Windows

1. Install and open Sideloadly from its official website.
2. Connect the iPhone by USB and unlock it.
3. If iOS asks whether to trust the computer, choose Trust only on your own computer.
4. In Sideloadly, select the connected device.
5. Drag LiveListen-unsigned.ipa into the IPA area.
6. Enter your own Apple Account in Sideloadly when prompted. Do not send credentials to anyone or store them in GitHub.
7. Start the signing/install process and follow the on-screen prompts.
8. If iOS requires Developer Mode for the installed developer-signed app, enable it through the iPhone's Privacy & Security settings and follow the device prompts.
9. Open LiveListen and allow microphone access when asked.

Sideloadly's interface and requirements can change. Follow its current official guide if a screen differs from this tutorial.

## 4. Using LiveListen

1. Connect headphones before starting monitoring. This reduces the risk of feedback.
2. Open LiveListen and tap Start monitoring.
3. Keep the iPhone's output volume low at first.
4. Adjust gain gradually. Higher gain may distort audio and may become uncomfortably loud.
5. Turn on Voice Focus to try Apple's voice-processing mode. iOS may change the available audio route; some Bluetooth or other routes may behave differently.
6. Tap Record microphone only when you intend to record. Tap Stop recording to finish.
7. The latest recording is kept in the app's private Documents storage. Use Delete in the app to remove it.

Get permission before recording other people and follow applicable privacy laws.

## 5. Re-signing and refresh

An unsigned IPA cannot be installed directly. Sideloadly signs it using the Apple Account you provide locally.

Apps signed with a free Apple Account generally have a short signing validity period (commonly seven days), after which the app must be signed again. Sideloadly offers automatic refresh features, but they depend on its companion components, device pairing, the PC being available, and network conditions. Do not assume refresh will happen while the PC is off or the phone is away from it. Consult Sideloadly's current documentation for exact behavior.

GitHub Actions only compiles and packages the app. It does not sign the app with your Apple Account and does not perform the weekly refresh.

## 6. Troubleshooting

### The iPhone is not detected

- Unlock the iPhone and reconnect the cable.
- Try a different data-capable USB port or cable.
- Check Apple's device drivers and Sideloadly's current Windows setup instructions.
- Approve the Trust prompt only if this is your own trusted computer.

### The app cannot be installed

- Confirm that the GitHub workflow completed successfully and that you extracted the IPA artifact.
- Re-run the signing/install process in Sideloadly.
- Check the Apple Account signing status and any on-device developer trust or Developer Mode prompts.
- If the signing period expired, sign and install the app again.

### No microphone audio

- Open iPhone Settings and allow LiveListen microphone access.
- Disconnect and reconnect the headset.
- Stop and restart monitoring after changing audio routes.
- Try with a supported wired headset or the iPhone microphone to isolate a Bluetooth routing issue.

### Voice Focus changes the route

This is expected on some configurations. Apple's voice-chat audio mode is optimized for two-way voice communication and can limit the available routes. Turn Voice Focus off if the selected headset stops working.

## 7. Building locally on a Mac (optional)

1. Install Xcode from Apple.
2. Install XcodeGen with: brew install xcodegen
3. Clone the repository.
4. In the repository folder, run: xcodegen generate
5. Open LiveListen.xcodeproj in Xcode.
6. Select your iPhone or a simulator and build.

A locally signed installation requires your own Apple developer signing setup. This repository does not include certificates or provisioning profiles.
