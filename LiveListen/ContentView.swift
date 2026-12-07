import SwiftUI

private enum LiveListenPalette {
    static let background = Color(red: 0.018, green: 0.030, blue: 0.052)
    static let backgroundDeep = Color(red: 0.010, green: 0.018, blue: 0.034)
    static let panelTop = Color(red: 0.075, green: 0.105, blue: 0.150)
    static let panelBottom = Color(red: 0.032, green: 0.052, blue: 0.082)
    static let panelGlass = Color(red: 0.105, green: 0.135, blue: 0.180)
    static let border = Color(red: 0.29, green: 0.36, blue: 0.46)
    static let primary = Color(red: 0.94, green: 0.96, blue: 0.99)
    static let secondary = Color(red: 0.68, green: 0.73, blue: 0.81)
    static let muted = Color(red: 0.39, green: 0.47, blue: 0.59)
    static let recording = Color(red: 0.94, green: 0.25, blue: 0.31)
}

struct ContentView: View {
    @EnvironmentObject private var audio: AudioMonitor
    @State private var showPrivacyNote = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    LiveListenPalette.background,
                    LiveListenPalette.backgroundDeep,
                    Color.black
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            Circle()
                .fill(Color(red: 0.12, green: 0.19, blue: 0.29).opacity(0.24))
                .frame(width: 330, height: 330)
                .blur(radius: 100)
                .offset(x: 175, y: -370)
                .allowsHitTesting(false)

            ScrollView {
                VStack(spacing: 15) {
                    header
                    monitoringPanel
                    gainPanel
                    voiceFocusPanel
                    recordingPanel
                    footer
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
                .padding(.bottom, 30)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
            .scrollIndicators(.hidden)
        }
        .alert("Microphone and privacy", isPresented: $showPrivacyNote) {
            Button("Got it", role: .cancel) { }
        } message: {
            Text("LiveListen uses the microphone after you start monitoring. Recording begins only when you press Record. Files stay in this app's local storage. Get permission before recording other people.")
        }
        .animation(.easeInOut(duration: 0.22), value: audio.isMonitoring)
        .animation(.easeInOut(duration: 0.22), value: audio.isRecording)
    }

    private var header: some View {
        VStack(spacing: 13) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .fill(Color.white.opacity(0.055))
                        .overlay {
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .stroke(LiveListenPalette.border.opacity(0.72), lineWidth: 1)
                        }

                    Image(systemName: "waveform")
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundStyle(LiveListenPalette.primary)
                }
                .frame(width: 47, height: 47)

                VStack(alignment: .leading, spacing: 3) {
                    Text("LIVELISTEN")
                        .font(.system(size: 19, weight: .bold, design: .monospaced))
                        .tracking(1.25)
                        .foregroundStyle(LiveListenPalette.primary)

                    Text("LISTEN  /  RECORD  /  FOCUS")
                        .font(.system(size: 8, weight: .medium, design: .monospaced))
                        .tracking(1.1)
                        .foregroundStyle(LiveListenPalette.secondary)
                }

                Spacer(minLength: 8)

                Button {
                    showPrivacyNote = true
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(LiveListenPalette.primary)
                        .frame(width: 43, height: 43)
                        .background(Color.white.opacity(0.055), in: Circle())
                        .overlay(Circle().stroke(LiveListenPalette.border.opacity(0.7), lineWidth: 1))
                }
                .accessibilityLabel("Privacy and app information")
            }

            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [
                            LiveListenPalette.border.opacity(0.05),
                            LiveListenPalette.border.opacity(0.85),
                            LiveListenPalette.border.opacity(0.05)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 1)
        }
        .padding(.top, 3)
        .padding(.bottom, 2)
    }

    private var monitoringPanel: some View {
        VStack(spacing: 15) {
            HStack {
                sectionLabel("01", "LIVE INPUT")

                Spacer()

                HStack(spacing: 7) {
                    Circle()
                        .fill(audio.isMonitoring ? LiveListenPalette.primary : LiveListenPalette.muted)
                        .frame(width: 6, height: 6)

                    Text(audio.isMonitoring ? "ACTIVE" : "STANDBY")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .tracking(1.2)
                        .foregroundStyle(LiveListenPalette.secondary)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(Color.white.opacity(0.045), in: Capsule())
                .overlay(Capsule().stroke(LiveListenPalette.border.opacity(0.45), lineWidth: 1))
            }

            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.055), lineWidth: 1)
                    .frame(width: 166, height: 166)

                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [
                                LiveListenPalette.primary.opacity(0.82),
                                LiveListenPalette.muted.opacity(0.24),
                                LiveListenPalette.primary.opacity(0.48)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.5
                    )
                    .frame(width: 143, height: 143)

                Circle()
                    .stroke(Color.white.opacity(0.10), lineWidth: 5)
                    .frame(width: 125, height: 125)
                    .blur(radius: 7)

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                LiveListenPalette.panelGlass.opacity(0.95),
                                LiveListenPalette.backgroundDeep.opacity(0.98)
                            ],
                            center: .center,
                            startRadius: 8,
                            endRadius: 72
                        )
                    )
                    .frame(width: 116, height: 116)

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
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(LiveListenPalette.secondary)
                    .multilineTextAlignment(.center)
            }

            PixelWaveform(isActive: audio.isMonitoring)
                .frame(height: 34)
                .padding(.horizontal, 4)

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
                        .font(.system(size: 12, weight: .bold))

                    Text(audio.isMonitoring ? "STOP LISTENING" : "START MONITORING")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .tracking(1.15)

                    Spacer()

                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 10, weight: .semibold))
                        .opacity(0.65)
                }
                .foregroundStyle(audio.isMonitoring ? LiveListenPalette.primary : LiveListenPalette.backgroundDeep)
                .padding(.horizontal, 16)
                .padding(.vertical, 15)
                .background(
                    audio.isMonitoring
                        ? Color.white.opacity(0.075)
                        : LiveListenPalette.primary,
                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(
                            audio.isMonitoring ? LiveListenPalette.border : Color.white.opacity(0.75),
                            lineWidth: 1
                        )
                }
            }
            .buttonStyle(.plain)
        }
        .padding(18)
        .glassPanel(pixelCorners: true)
    }

    private var gainPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center) {
                Label {
                    Text("GAIN")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .tracking(1.1)
                } icon: {
                    Image(systemName: "mic")
                        .font(.system(size: 15, weight: .medium))
                }
                .foregroundStyle(LiveListenPalette.primary)

                Spacer()

                Text(String(format: "%.1fx", audio.gain))
                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                    .monospacedDigit()
                    .foregroundStyle(LiveListenPalette.primary)
            }

            Slider(value: $audio.gain, in: 1...5, step: 0.5)
                .tint(LiveListenPalette.primary)
                .disabled(!audio.isMonitoring)
                .accessibilityLabel("Microphone gain")

            HStack {
                Text("1.0x  /  ORIGINAL")
                Spacer()
                Text("5.0x  /  MAX")
            }
            .font(.system(size: 8, weight: .medium, design: .monospaced))
            .tracking(0.45)
            .foregroundStyle(LiveListenPalette.secondary)

            HStack(alignment: .top, spacing: 7) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 10, weight: .semibold))

                Text("High gain can distort sound and may be too loud. Keep output volume low and increase it gradually.")
                    .font(.system(size: 10))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(LiveListenPalette.secondary)
            .padding(.top, 1)
        }
        .padding(17)
        .glassPanel()
    }

    private var voiceFocusPanel: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.white.opacity(0.055))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(LiveListenPalette.border.opacity(0.42), lineWidth: 1)
                    }

                Image(systemName: "waveform.badge.mic")
                    .font(.system(size: 19, weight: .medium))
                    .foregroundStyle(LiveListenPalette.primary)
            }
            .frame(width: 43, height: 43)

            VStack(alignment: .leading, spacing: 4) {
                Text("VOICE FOCUS")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .tracking(0.8)
                    .foregroundStyle(LiveListenPalette.primary)

                Text("Reduce background noise")
                    .font(.system(size: 10))
                    .foregroundStyle(LiveListenPalette.secondary)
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
        .padding(15)
        .glassPanel()
    }

    private var recordingPanel: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                sectionLabel("02", "LOCAL RECORDING")

                Spacer()

                HStack(spacing: 7) {
                    Circle()
                        .fill(audio.isRecording ? LiveListenPalette.recording : LiveListenPalette.muted)
                        .frame(width: 7, height: 7)

                    Text(audio.isRecording ? "RECORDING" : "ON DEVICE")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .tracking(0.9)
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
                        .tracking(0.75)

                    Spacer()

                    Text("LOCAL FILE")
                        .font(.system(size: 8, weight: .medium, design: .monospaced))
                        .tracking(0.7)
                        .foregroundStyle(LiveListenPalette.secondary)
                }
                .foregroundStyle(LiveListenPalette.primary)
                .padding(.horizontal, 14)
                .padding(.vertical, 15)
                .background(
                    audio.isRecording
                        ? LiveListenPalette.recording.opacity(0.09)
                        : Color.white.opacity(0.055),
                    in: RoundedRectangle(cornerRadius: 13, style: .continuous)
                )
                .overlay {
                    RoundedRectangle(cornerRadius: 13, style: .continuous)
                        .stroke(
                            audio.isRecording
                                ? LiveListenPalette.recording.opacity(0.60)
                                : LiveListenPalette.border.opacity(0.70),
                            lineWidth: 1
                        )
                }
            }
            .buttonStyle(.plain)
            .disabled(!audio.isMonitoring)
            .opacity(audio.isMonitoring ? 1 : 0.52)

            if let url = audio.latestRecordingURL {
                HStack(spacing: 10) {
                    Image(systemName: "waveform")
                        .foregroundStyle(LiveListenPalette.secondary)

                    Text(url.lastPathComponent)
                        .font(.system(size: 9, weight: .medium, design: .monospaced))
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
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(LiveListenPalette.primary)
                    }
                    .accessibilityLabel(audio.isPlayingRecording ? "Stop playback" : "Play latest recording")
                    .disabled(audio.isMonitoring)

                    Button {
                        audio.deleteLatestRecording()
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(LiveListenPalette.secondary)
                    }
                    .accessibilityLabel("Delete latest recording")
                }
                .padding(.top, 2)
            }

            Text("Recording starts only when you press the button. Files remain in this app's private storage.")
                .font(.system(size: 10))
                .foregroundStyle(LiveListenPalette.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(17)
        .glassPanel(pixelCorners: true)
    }

    private var footer: some View {
        VStack(spacing: 9) {
            if let message = audio.errorMessage {
                Text(message)
                    .font(.system(size: 11))
                    .foregroundStyle(LiveListenPalette.secondary)
                    .multilineTextAlignment(.center)
            }

            HStack(spacing: 8) {
                Image(systemName: "shield.lefthalf.filled")
                    .font(.system(size: 11))

                Text("HEADPHONES RECOMMENDED  /  LOW VOLUME FIRST")
                    .font(.system(size: 8, weight: .medium, design: .monospaced))
                    .tracking(0.35)
            }
            .foregroundStyle(LiveListenPalette.muted)

            Text("—  LISTEN.  RECORD.  FOCUS.  —")
                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                .tracking(1.1)
                .foregroundStyle(LiveListenPalette.secondary.opacity(0.82))
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 3)
    }

    private func sectionLabel(_ number: String, _ title: String) -> some View {
        HStack(spacing: 8) {
            Text(number)
                .foregroundStyle(LiveListenPalette.muted)

            Text("/")
                .foregroundStyle(LiveListenPalette.border)

            Text(title)
                .foregroundStyle(LiveListenPalette.secondary)
        }
        .font(.system(size: 9, weight: .bold, design: .monospaced))
        .tracking(1.0)
    }
}

private struct PixelWaveform: View {
    let isActive: Bool

    private let heights: [CGFloat] = [
        9, 15, 23, 13, 28, 19, 34, 23, 15, 30, 39,
        22, 14, 27, 36, 18, 29, 41, 24, 16, 31, 21,
        35, 18, 27, 13, 22, 16, 9
    ]

    var body: some View {
        HStack(alignment: .center, spacing: 4) {
            ForEach(heights.indices, id: \.self) { index in
                Rectangle()
                    .fill(
                        isActive && index.isMultiple(of: 3)
                            ? LiveListenPalette.primary
                            : LiveListenPalette.muted.opacity(isActive ? 0.78 : 0.48)
                    )
                    .frame(maxWidth: .infinity)
                    .frame(height: heights[index])
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }
}

private struct PixelCornerFrame: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let arm = min(17, min(rect.width, rect.height) * 0.16)
        let w = rect.width
        let h = rect.height

        path.move(to: CGPoint(x: 0, y: arm))
        path.addLine(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: arm, y: 0))

        path.move(to: CGPoint(x: w - arm, y: 0))
        path.addLine(to: CGPoint(x: w, y: 0))
        path.addLine(to: CGPoint(x: w, y: arm))

        path.move(to: CGPoint(x: w, y: h - arm))
        path.addLine(to: CGPoint(x: w, y: h))
        path.addLine(to: CGPoint(x: w - arm, y: h))

        path.move(to: CGPoint(x: arm, y: h))
        path.addLine(to: CGPoint(x: 0, y: h))
        path.addLine(to: CGPoint(x: 0, y: h - arm))

        return path
    }
}

private struct GlassPanel: ViewModifier {
    var pixelCorners = false

    func body(content: Content) -> some View {
        content
            .background {
                RoundedRectangle(cornerRadius: 21, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                LiveListenPalette.panelTop,
                                LiveListenPalette.panelBottom
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay {
                        RoundedRectangle(cornerRadius: 21, style: .continuous)
                            .fill(Color.white.opacity(0.018))
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: 21, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                LiveListenPalette.border.opacity(0.92),
                                Color.white.opacity(0.045),
                                LiveListenPalette.border.opacity(0.35)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .overlay {
                if pixelCorners {
                    PixelCornerFrame()
                        .stroke(LiveListenPalette.secondary.opacity(0.68), lineWidth: 1.15)
                        .padding(1)
                        .allowsHitTesting(false)
                }
            }
            .shadow(color: .black.opacity(0.24), radius: 15, x: 0, y: 8)
    }
}

private extension View {
    func glassPanel(pixelCorners: Bool = false) -> some View {
        modifier(GlassPanel(pixelCorners: pixelCorners))
    }
}
