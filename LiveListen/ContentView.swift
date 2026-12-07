import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var audio: AudioMonitor
    @State private var showPrivacyNote = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(red: 0.035, green: 0.045, blue: 0.09),
                                    Color(red: 0.08, green: 0.07, blue: 0.16),
                                    Color(red: 0.025, green: 0.03, blue: 0.06)],
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            Circle().fill(Color.cyan.opacity(0.13)).frame(width: 260, height: 260)
                .blur(radius: 70).offset(x: 150, y: -280)
            ScrollView {
                VStack(spacing: 22) {
                    header
                    statusCard
                    gainCard
                    voiceFocusCard
                    recordingCard
                    safetyNote
                }
                .padding(.horizontal, 20).padding(.top, 18).padding(.bottom, 32)
            }
        }
        .alert("Microphone and privacy", isPresented: $showPrivacyNote) {
            Button("Got it", role: .cancel) { }
        } message: {
            Text("LiveListen uses the microphone after you start monitoring. Recordings begin only when you press Record and stay in this app's local storage. Get permission before recording other people.")
        }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text("LIVELISTEN").font(.system(size: 12, weight: .bold, design: .rounded))
                    .tracking(3).foregroundStyle(.cyan)
                Text("Hear every detail.").font(.system(size: 29, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
            }
            Spacer()
            Button { showPrivacyNote = true } label: {
                Image(systemName: "info").font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white).frame(width: 42, height: 42)
                    .background(.white.opacity(0.09), in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.13), lineWidth: 1))
            }
            .accessibilityLabel("Privacy information")
        }
    }

    private var statusCard: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle().stroke(.white.opacity(0.08), lineWidth: 1).frame(width: 142, height: 142)
                Circle().fill(audio.isMonitoring ? Color.cyan.opacity(0.16) : .white.opacity(0.04))
                    .frame(width: 122, height: 122)
                Image(systemName: audio.isMonitoring ? "waveform" : "waveform.slash")
                    .font(.system(size: 42, weight: .light))
                    .foregroundStyle(audio.isMonitoring ? .cyan : .white.opacity(0.55))
            }
            VStack(spacing: 5) {
                Text(audio.isMonitoring ? "Monitoring active" : "Ready to listen")
                    .font(.system(size: 20, weight: .semibold, design: .rounded)).foregroundStyle(.white)
                Text(audio.isMonitoring ? "Audio is routed to your selected output" : "Connect headphones for the best experience")
                    .font(.system(size: 13)).foregroundStyle(.white.opacity(0.58)).multilineTextAlignment(.center)
            }
            Button {
                Task {
                    if audio.isMonitoring { audio.stopMonitoring() }
                    else { await audio.startMonitoring() }
                }
            } label: {
                HStack(spacing: 9) {
                    Image(systemName: audio.isMonitoring ? "stop.fill" : "play.fill")
                    Text(audio.isMonitoring ? "Stop monitoring" : "Start monitoring")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color(red: 0.025, green: 0.045, blue: 0.08))
                .frame(maxWidth: .infinity).padding(.vertical, 16)
                .background(LinearGradient(colors: [.cyan, Color(red: 0.42, green: 0.82, blue: 1)],
                                           startPoint: .leading, endPoint: .trailing),
                            in: RoundedRectangle(cornerRadius: 17, style: .continuous))
            }
            .buttonStyle(.plain)
        }
        .padding(22).glassCard()
    }

    private var gainCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Label("Microphone gain", systemImage: "slider.horizontal.3")
                    .font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                Spacer()
                Text("\(audio.gain, specifier: "%.1f")x")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.cyan).monospacedDigit()
            }
            Slider(value: $audio.gain, in: 1...5, step: 0.5).tint(.cyan).disabled(!audio.isMonitoring)
            HStack {
                Text("1x · Original")
                Spacer()
                Text("5x · High gain")
            }
            .font(.system(size: 11, weight: .medium)).foregroundStyle(.white.opacity(0.48))
            Text("High gain can distort sound and may be too loud. Keep device volume low and increase it gradually.")
                .font(.system(size: 12)).foregroundStyle(.orange.opacity(0.9))
        }
        .padding(19).glassCard()
    }

    private var voiceFocusCard: some View {
        HStack(spacing: 14) {
            Image(systemName: "waveform.badge.mic").font(.system(size: 22)).foregroundStyle(.cyan)
                .frame(width: 44, height: 44).background(.cyan.opacity(0.12), in: RoundedRectangle(cornerRadius: 13))
            VStack(alignment: .leading, spacing: 4) {
                Text("Voice Focus").font(.system(size: 15, weight: .semibold)).foregroundStyle(.white)
                Text("Apple voice processing · route dependent")
                    .font(.system(size: 11)).foregroundStyle(.white.opacity(0.52))
            }
            Spacer()
            Toggle("Voice Focus", isOn: Binding(
                get: { audio.voiceFocusEnabled },
                set: { enabled in Task { await audio.setVoiceFocus(enabled) } }
            ))
            .labelsHidden().tint(.cyan).disabled(audio.isRecording)
        }
        .padding(17).glassCard()
    }

    private var recordingCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Label("Local recording", systemImage: "record.circle")
                    .font(.system(size: 16, weight: .semibold)).foregroundStyle(.white)
                Spacer()
                Circle().fill(audio.isRecording ? .red : .white.opacity(0.25)).frame(width: 8, height: 8)
                Text(audio.isRecording ? "RECORDING" : "ON DEVICE")
                    .font(.system(size: 10, weight: .bold)).tracking(1)
                    .foregroundStyle(audio.isRecording ? .red : .white.opacity(0.5))
            }
            Button {
                if audio.isRecording { audio.stopRecording() } else { audio.startRecording() }
            } label: {
                HStack {
                    Image(systemName: audio.isRecording ? "stop.fill" : "record.circle")
                    Text(audio.isRecording ? "Stop recording" : "Record microphone")
                    Spacer()
                    Text(audio.isRecording ? "Saving locally" : "Private storage")
                        .font(.system(size: 11)).foregroundStyle(.white.opacity(0.5))
                }
                .font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
                .padding(15).background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
            }
            .buttonStyle(.plain).disabled(!audio.isMonitoring)
            if let url = audio.latestRecordingURL {
                HStack {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                    Text(url.lastPathComponent).font(.system(size: 11))
                        .foregroundStyle(.white.opacity(0.7)).lineLimit(1)
                    Spacer()
                    Button {
                        if audio.isPlayingRecording { audio.stopPlayback() }
                        else { audio.playLatestRecording() }
                    } label: {
                        Label(audio.isPlayingRecording ? "Stop" : "Play",
                              systemImage: audio.isPlayingRecording ? "stop.fill" : "play.fill")
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.cyan)
                    .disabled(audio.isMonitoring)
                    Button("Delete") { audio.deleteLatestRecording() }
                        .font(.system(size: 12, weight: .semibold)).foregroundStyle(.red.opacity(0.9))
                }
            }
            Text("Recording starts only when you press the button. Files stay in the app's private storage; no cloud upload or export.")
                .font(.system(size: 11)).foregroundStyle(.white.opacity(0.48))
        }
        .padding(19).glassCard()
    }

    private var safetyNote: some View {
        VStack(spacing: 7) {
            if let message = audio.errorMessage {
                Text(message).font(.system(size: 12)).foregroundStyle(.orange).multilineTextAlignment(.center)
            }
            Text("Use headphones · Start at low volume · Ask permission before recording")
                .font(.system(size: 11, weight: .medium)).foregroundStyle(.white.opacity(0.42))
                .multilineTextAlignment(.center)
            Text("Created by Hatem Dardour").font(.system(size: 10, weight: .medium))
                .foregroundStyle(.white.opacity(0.28))
        }
        .frame(maxWidth: .infinity).padding(.top, 2)
    }
}

private struct GlassCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial.opacity(0.55), in: RoundedRectangle(cornerRadius: 25, style: .continuous))
            .background(Color.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 25, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 25, style: .continuous)
                .stroke(LinearGradient(colors: [.white.opacity(0.18), .white.opacity(0.035)],
                                       startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1))
    }
}
private extension View {
    func glassCard() -> some View { modifier(GlassCard()) }
}
