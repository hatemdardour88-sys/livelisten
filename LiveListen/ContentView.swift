import SwiftUI

private enum LiveListenPalette {
    static let background = Color(red: 0.018, green: 0.027, blue: 0.043)
    static let backgroundRaised = Color(red: 0.035, green: 0.050, blue: 0.073)
    static let panelTop = Color(red: 0.075, green: 0.091, blue: 0.122)
    static let panelBottom = Color(red: 0.039, green: 0.052, blue: 0.075)
    static let border = Color(red: 0.25, green: 0.29, blue: 0.36)
    static let primary = Color(red: 0.94, green: 0.95, blue: 0.97)
    static let secondary = Color(red: 0.67, green: 0.71, blue: 0.77)
    static let muted = Color(red: 0.43, green: 0.48, blue: 0.56)
    static let recording = Color(red: 0.94, green: 0.25, blue: 0.28)
}

struct ContentView: View {
    @EnvironmentObject private var audio: AudioMonitor
    @State private var showPrivacyNote = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    LiveListenPalette.backgroundRaised,
                    LiveListenPalette.background,
                    Color(red: 0.012, green: 0.018, blue: 0.030)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color(red: 0.15, green: 0.20, blue: 0.29).opacity(0.22))
                .frame(width: 310, height: 310)
                .blur(radius: 85)
                .offset(x: 170, y: -350)
                .allowsHitTesting(false)

            ScrollView {
                VStack(spacing: 17) {
                    header
                    monitoringPanel
                    gainPanel
                    voiceFocusPanel
                    recordingPanel
                    footer
                }
                .padding(.horizontal, 19)
                .padding(.top, 14)
                .padding(.bottom, 30)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
        }
        .alert("Microphone and privacy", isPresented: $showPrivacyNote) {
            Button("Got it", role: .cancel) { }
        } message: {
            Text("LiveListen uses the microphone after you start monitoring. Recording starts only when you press Record. Files stay in this app's local storage. Get permission before recording other people.")
        }
        .animation(.easeInOut(duration: 0.22), value: audio.isMonitoring)
        .animation(.easeInOut(duration: 0.22), value: audio.isRecording)
    }

    private var header: some View {
        HStack(spacing: 13) {
            ZStack {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(Color.white.opacity(0.055))
                    .overlay {
                        RoundedRectangle(cornerRadius: 13, style: .continuous)
                            .stroke(LiveListenPalette.border.opacity(0.7), lineWidth: 1)
                    }
                Image(systemName: "waveform")
                    .font(.system(size: 22, weight: .medium))
                    .foregroundStyle(LiveListenPalette.primary)
            }
            .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: 4) {
                Text("LIVELISTEN")
                    .font(.system(size: 19, weight: .bold, design: .monospaced))
                    .tracking(1.1)
                    .foregroundStyle(LiveListenPalette.primary)

                Text("HEAR EVERY DETAIL")
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .tracking(2.6)
                    .foregroundStyle(LiveListenPalette.secondary)
            }

            Spacer(minLength: 8)

            Button {
                showPrivacyNote = true
            } label: {
                Image(systemName: "info")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(LiveListenPalette.primary)
                    .frame(width: 43, height: 43)
                    .background(Color.white.opacity(0.055), in: Circle())
                    .overlay(Circle().stroke(LiveListenPalette.border.opacity(0.8), lineWidth: 1))
            }
            .accessibilityLabel("Privacy information")
        }
        .padding(.top, 5)
        .padding(.bottom, 3)
    }

    private var monitoringPanel: some View {
        VStack(spacing: 17) {
            HStack {
                Text("01 / LIVE INPUT")
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .tracking(1.6)
                    .foregroundStyle(LiveListenPalette.secondary)

                Spacer()

                HStack(spacing: 7) {
                    Circle()
                        .fill(audio.isMonitoring ? LiveListenPalette.primary : LiveListenPalette.muted)
                        .frame(width: 6, height: 6)
                    Text(audio.isMonitoring ? "ACTIVE" : "STANDBY")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .tracking(1.1)
                        .foregroundStyle(LiveListenPalette.secondary)
                }
            }

            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.07), lineWidth: 1)
                    .frame(width: 152, height: 152)

                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [LiveListenPalette.primary.opacity(0.75), LiveListenPalette.muted.opacity(0.3)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.5
                    )
                    .frame(width: 128, height: 128)

                Circle()
                    .fill(Color.white.opacity(audio.isMonitoring ? 0.09 : 0.035))
                    .frame(width: 112, height: 112)

                Image(systemName: audio.isMonitoring ? "mic.fill" : "mic")
                    .font(.system(size: 39, weight: .light))
                    .foregroundStyle(LiveListenPalette.primary)
            }
            .padding(.top, 2)
            .accessibilityHidden(true)

            VStack(spacing: 5) {
                Text(audio.isMonitoring ? "Listening..." : "Ready to listen")
                    .font(.system(size: 21, weight: .semibold, design: .monospaced))
                    .foregroundStyle(LiveListenPalette.primary)

                Text(audio.isMonitoring
                     ? "Audio is routed to your selected output"
                     : "Connect headphones for the best experience")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(LiveListenPalette.secondary)
                    .multilineTextAlignment(.center)
            }

            SignalBars(isActive: audio.isMonitoring)
                .padding(.horizontal, 7)
                .padding(.top, 1)

            Button {
                Task {
                    if audio.isMonitoring {
                        audio.stopMonitoring()
                    } else {
                        await audio.startMonitoring()
                    }
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: audio.isMonitoring ? "stop.fill" : "play.fill")
                        .font(.system(size: 13, weight: .bold))
                    Text(audio.isMonitoring ? "STOP LISTENING" : "START MONITORING")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .tracking(1.1)
                }
                .foregroundStyle(audio.isMonitoring ? LiveListenPalette.primary : LiveListenPalette.background)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    audio.isMonitoring ? Color.white.opacity(0.075) : LiveListenPalette.primary,
                    in: RoundedRectangle(cornerRadius: 15, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 15, style: .continuous)
                        .stroke(
                            audio.isMonitoring ? LiveListenPalette.border : Color.white.opacity(0.8),
                            lineWidth: 1
                        )
                }
            }
            .buttonStyle(.plain)
        }
        .padding(19)
        .retroPanel()
    }

    private var gainPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center) {
                Label {
                    Text("MICROPHONE GAIN")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .tracking(0.8)
                } icon: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 15, weight: .medium))
                }
                .foregroundStyle(LiveListenPalette.primary)

                Spacer()

                Text("\(audio.gain, specifier: "%.1f")x")
                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(LiveListenPalette.primary)
            }

            Slider(value: $audio.gain, in: 1...5, step: 0.5)
                .tint(LiveListenPalette.primary)
                .disabled(!audio.isMonitoring)
                .accessibilityLabel("Microphone gain")

            HStack {
                Text("1x  /  ORIGINAL")
                Spacer()
                Text("5x  /  HIGH GAIN")
            }
            .font(.system(size: 9, weight: .medium, design: .monospaced))
            .tracking(0.35)
            .foregroundStyle(LiveListenPalette.secondary)

            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 11, weight: .semibold))
                Text("High gain can distort sound and may be too loud. Keep output volume low and increase it gradually.")
                    .font(.system(size: 11))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(LiveListenPalette.secondary)
            .padding(.top, 2)
        }
        .padding(18)
        .retroPanel()
    }

    private var voiceFocusPanel: some View {
        HStack(spacing: 13) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.white.opacity(0.055))
                Image(systemName: "waveform.badge.mic")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(LiveListenPalette.primary)
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 4) {
                Text("VOICE FOCUS")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .tracking(0.6)
                    .foregroundStyle(LiveListenPalette.primary)

                Text("Apple voice processing · route dependent")
                    .font(.system(size: 10))
                    .foregroundStyle(LiveListenPalette.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 5)

            Toggle("Voice Focus", isOn: Binding(
                get: { audio.voiceFocusEnabled },
                set: { enabled in
                    Task { await audio.setVoiceFocus(enabled) }
                }
            ))
            .labelsHidden()
            .tint(LiveListenPalette.secondary)
            .disabled(audio.isRecording)
            .accessibilityLabel("Voice Focus")
        }
        .padding(16)
        .retroPanel()
    }

    private var recordingPanel: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                Label {
                    Text("LOCAL RECORDING")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .tracking(0.8)
                } icon: {
                    Image(systemName: "record.circle")
                        .font(.system(size: 15, weight: .medium))
                }
                .foregroundStyle(LiveListenPalette.primary)

                Spacer()

                HStack(spacing: 7) {
                    Circle()
                        .fill(audio.isRecording ? LiveListenPalette.recording : LiveListenPalette.muted)
                        .frame(width: 7, height: 7)
                    Text(audio.isRecording ? "RECORDING" : "ON DEVICE")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .tracking(0.8)
                        .foregroundStyle(audio.isRecording ? LiveListenPalette.recording : LiveListenPalette.secondary)
                }
            }

            Button {
                if audio.isRecording {
                    audio.stopRecording()
                } else {
                    audio.startRecording()
                }
            } label: {
                HStack(spacing: 10) {
                    Circle()
                        .fill(LiveListenPalette.recording)
                        .frame(width: 9, height: 9)

                    Text(audio.isRecording ? "STOP RECORDING" : "START RECORDING")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .tracking(0.8)

                    Spacer()

                    Text(audio.isRecording ? "SAVING LOCALLY" : "PRIVATE STORAGE")
                        .font(.system(size: 8, weight: .medium, design: .monospaced))
                        .tracking(0.4)
                        .foregroundStyle(LiveListenPalette.secondary)
                }
                .foregroundStyle(LiveListenPalette.primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 15)
                .background(Color.white.opacity(0.055), in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .stroke(LiveListenPalette.border.opacity(0.75), lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
            .disabled(!audio.isMonitoring)
            .opacity(audio.isMonitoring ? 1 : 0.55)

            if let url = audio.latestRecordingURL {
                HStack(spacing: 10) {
                    Image(systemName: "waveform")
                        .foregroundStyle(LiveListenPalette.secondary)

                    Text(url.lastPathComponent)
                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                        .foregroundStyle(LiveListenPalette.secondary)
                        .lineLimit(1)

                    Spacer(minLength: 4)

                    Button {
                        if audio.isPlayingRecording {
                            audio.stopPlayback()
                        } else {
                            audio.playLatestRecording()
                        }
                    } label: {
                        Image(systemName: audio.isPlayingRecording ? "stop.fill" : "play.fill")
                            .foregroundStyle(LiveListenPalette.primary)
                    }
                    .accessibilityLabel(audio.isPlayingRecording ? "Stop playback" : "Play latest recording")
                    .disabled(audio.isMonitoring)

                    Button {
                        audio.deleteLatestRecording()
                    } label: {
                        Image(systemName: "trash")
                            .foregroundStyle(LiveListenPalette.secondary)
                    }
                    .accessibilityLabel("Delete latest recording")
                }
                .padding(.top, 3)
            }

            Text("Recording begins only when you press the button. Files stay in this app's private storage; nothing is uploaded.")
                .font(.system(size: 10))
                .foregroundStyle(LiveListenPalette.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .retroPanel()
    }

    private var footer: some View {
        VStack(spacing: 9) {
            if let message = audio.errorMessage {
                Text(message)
                    .font(.system(size: 11))
                    .foregroundStyle(LiveListenPalette.secondary)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 9) {
                Image(systemName: "shield.lefthalf.filled")
                    .font(.system(size: 12))
                Text("USE HEADPHONES  ·  START AT LOW VOLUME")
                    .font(.system(size: 9, weight: .medium, design: .monospaced))
                    .tracking(0.45)
            }
            .foregroundStyle(LiveListenPalette.muted)

            Text("CREATED BY HATEM DARDOUR")
                .font(.system(size: 8, weight: .medium, design: .monospaced))
                .tracking(1.4)
                .foregroundStyle(LiveListenPalette.muted.opacity(0.8))
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 2)
    }
}

private struct SignalBars: View {
    let isActive: Bool

    private let heights: [CGFloat] = [
        12, 20, 15, 29, 38, 22, 17, 31, 43, 25, 18,
        34, 45, 24, 16, 29, 39, 21, 14, 27, 18
    ]

    var body: some View {
        HStack(alignment: .center, spacing: 5) {
            ForEach(heights.indices, id: \.self) { index in
                Capsule()
                    .fill(
                        isActive && index.isMultiple(of: 3)
                            ? LiveListenPalette.primary
                            : LiveListenPalette.muted.opacity(isActive ? 0.85 : 0.48)
                    )
                    .frame(width: 3, height: heights[index])
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }
}

private struct RetroPanel: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                LinearGradient(
                    colors: [LiveListenPalette.panelTop, LiveListenPalette.panelBottom],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 21, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 21, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                LiveListenPalette.border.opacity(0.95),
                                Color.white.opacity(0.055)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .shadow(color: .black.opacity(0.22), radius: 16, x: 0, y: 9)
    }
}

private extension View {
    func retroPanel() -> some View {
        modifier(RetroPanel())
    }
}
