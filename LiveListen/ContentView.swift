import SwiftUI
import UIKit

private enum LiveListenPalette {
    static let midnight = Color(red: 0.018, green: 0.030, blue: 0.052)
    static let panel = Color(red: 0.055, green: 0.080, blue: 0.115)
    static let ink = Color(red: 0.94, green: 0.96, blue: 0.99)
    static let secondary = Color(red: 0.66, green: 0.72, blue: 0.80)
    static let red = Color(red: 0.94, green: 0.25, blue: 0.31)
}

struct ContentView: View {
    @EnvironmentObject private var audio: AudioMonitor
    @Environment(\.colorScheme) private var colorScheme
    @AppStorage("liveListenAppearance") private var appearance = "dark"
    @State private var showSettings = false
    @State private var transcriptionText: String?
    @State private var transcribingID: String?
    @State private var recordingToDelete: AudioMonitor.Recording?
    @State private var showDeleteConfirmation = false
    @State private var isUpdatingAppIcon = false

    private var dark: Bool { colorScheme == .dark }
    private var background: Color { dark ? LiveListenPalette.midnight : Color(red: 0.94, green: 0.96, blue: 0.98) }
    private var panel: Color { dark ? LiveListenPalette.panel : Color.white }
    private var primary: Color { dark ? LiveListenPalette.ink : Color(red: 0.08, green: 0.12, blue: 0.18) }
    private var secondary: Color { dark ? LiveListenPalette.secondary : Color(red: 0.30, green: 0.36, blue: 0.44) }

    var body: some View {
        ZStack {
            background.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 16) {
                    header
                    monitoringPanel
                    gainPanel
                    microphonePanel
                    recordingsPanel
                    footer
                }
                .padding(.horizontal, 18)
                .padding(.top, 14)
                .padding(.bottom, 30)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
            }
        }
        .preferredColorScheme(appearance == "system" ? nil : (appearance == "light" ? .light : .dark))
        .onAppear { updateAppIconForAppearance() }
        .onChange(of: appearance) { _, _ in updateAppIconForAppearance() }
        .onChange(of: colorScheme) { _, _ in updateAppIconForAppearance() }
        .sheet(isPresented: $showSettings) { settingsSheet }
        .alert("Transcription", isPresented: Binding(
            get: { transcriptionText != nil },
            set: { if !$0 { transcriptionText = nil } }
        )) {
            Button("Done", role: .cancel) { transcriptionText = nil }
            Button("Copy") {
                if let transcriptionText { UIPasteboard.general.string = transcriptionText }
            }
        } message: {
            Text(transcriptionText ?? "")
        }
        .confirmationDialog("Delete this recording?", isPresented: $showDeleteConfirmation, titleVisibility: .visible) {
            Button("Delete recording", role: .destructive) {
                if let recordingToDelete { audio.deleteRecording(recordingToDelete) }
                recordingToDelete = nil
            }
            Button("Cancel", role: .cancel) { recordingToDelete = nil }
        }
        .alert("LiveListen", isPresented: Binding(
            get: { audio.errorMessage != nil },
            set: { if !$0 { audio.clearError() } }
        )) {
            Button("OK", role: .cancel) { audio.clearError() }
        } message: {
            Text(audio.errorMessage ?? "")
        }
    }

    private var desiredAppIconName: String? {
        let useLightIcon = appearance == "light" || (appearance == "system" && colorScheme == .light)
        return useLightIcon ? "LightAppIcon" : nil
    }

    private func updateAppIconForAppearance() {
        guard UIApplication.shared.supportsAlternateIcons else { return }

        let desiredIcon = desiredAppIconName
        guard UIApplication.shared.alternateIconName != desiredIcon else { return }
        guard !isUpdatingAppIcon else { return }

        isUpdatingAppIcon = true
        UIApplication.shared.setAlternateIconName(desiredIcon) { error in
            DispatchQueue.main.async {
                self.isUpdatingAppIcon = false
                if let error {
                    print("LiveListen: app icon update failed: \\(error.localizedDescription)")
                }
                // Re-check after the system finishes in case the appearance changed mid-update.
                if UIApplication.shared.alternateIconName != self.desiredAppIconName {
                    self.updateAppIconForAppearance()
                }
            }
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            Image(systemName: "waveform")
                .font(.system(size: 22, weight: .semibold))
                .frame(width: 48, height: 48)
                .background(panel, in: RoundedRectangle(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 3) {
                Text("LIVELISTEN")
                    .font(.system(size: 19, weight: .black, design: .monospaced))
                    .tracking(1.2)
                Text("LISTEN  /  RECORD  /  FOCUS")
                    .font(.system(size: 8, weight: .semibold, design: .monospaced))
                    .tracking(1.1)
                    .foregroundStyle(secondary)
            }
            Spacer()
            Button { showSettings = true } label: {
                Image(systemName: "gearshape")
                    .font(.system(size: 17, weight: .medium))
                    .frame(width: 44, height: 44)
                    .background(panel, in: Circle())
            }
            .accessibilityLabel("Settings")
        }
        .foregroundStyle(primary)
    }

    private var monitoringPanel: some View {
        VStack(spacing: 16) {
            HStack {
                sectionLabel("01", "LIVE MONITOR")
                Spacer()
                Text(audio.isMonitoring ? "ACTIVE" : "STANDBY")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(secondary)
            }
            ZStack {
                Circle().stroke(secondary.opacity(0.22), lineWidth: 1).frame(width: 148, height: 148)
                Circle().fill(primary.opacity(0.045)).frame(width: 120, height: 120)
                Image(systemName: audio.isMonitoring ? "waveform" : "mic")
                    .font(.system(size: 42, weight: .light))
                    .foregroundStyle(primary)
            }
            Text(audio.isMonitoring ? "Audio is routed to your selected output" : "Use headphones and begin at a low volume.")
                .font(.system(size: 11))
                .foregroundStyle(secondary)
                .multilineTextAlignment(.center)
            Button {
                Task {
                    if audio.isMonitoring { audio.stopMonitoring() }
                    else { await audio.startMonitoring() }
                }
            } label: {
                Label(audio.isMonitoring ? "STOP LISTENING" : "START MONITORING",
                      systemImage: audio.isMonitoring ? "stop.fill" : "play.fill")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .tracking(0.8)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(audio.isMonitoring ? secondary.opacity(0.16) : primary,
                                in: RoundedRectangle(cornerRadius: 13))
                    .foregroundStyle(audio.isMonitoring ? primary : background)
            }
            .buttonStyle(.plain)
        }
        .padding(18)
        .background(panel, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(secondary.opacity(0.24), lineWidth: 1))
        .foregroundStyle(primary)
    }

    private var gainPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                sectionLabel("02", "MICROPHONE GAIN")
                Spacer()
                Text(String(format: "%.1fx", audio.gain))
                    .font(.system(size: 17, weight: .bold, design: .monospaced))
                    .foregroundStyle(primary)
            }
            Slider(value: $audio.gain, in: 1...5, step: 0.5).tint(primary)
            HStack {
                Text("1x ORIGINAL")
                Spacer()
                Text("5x MAX")
            }
            .font(.system(size: 8, weight: .medium, design: .monospaced))
            .foregroundStyle(secondary)
            Text("High gain can distort sound. Keep headphone volume low and increase it gradually.")
                .font(.system(size: 10))
                .foregroundStyle(secondary)
        }
        .padding(17)
        .background(panel, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(secondary.opacity(0.22), lineWidth: 1))
    }

    private var microphonePanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel("03", "MICROPHONE SOURCE")
            Picker("Microphone", selection: Binding(
                get: { audio.microphonePosition },
                set: { position in Task { await audio.setMicrophonePosition(position) } }
            )) {
                ForEach(AudioMonitor.MicrophonePosition.allCases) { position in
                    Text(position == .back ? "Back mic" : "Front mic").tag(position)
                }
            }
            .pickerStyle(.segmented)
            .disabled(audio.isRecording)
            Text(audio.actualMicrophoneDescription + " · Bluetooth headset microphones are not selected.")
                .font(.system(size: 10))
                .foregroundStyle(secondary)
        }
        .padding(17)
        .background(panel, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(secondary.opacity(0.22), lineWidth: 1))
    }

    private var recordingsPanel: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                sectionLabel("04", "RECORDING LIBRARY")
                Spacer()
                Text("\(audio.recordings.count) FILES")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundStyle(secondary)
            }
            Button {
                if audio.isRecording { audio.stopRecording() } else { audio.startRecording() }
            } label: {
                Label(audio.isRecording ? "STOP & SAVE RECORDING" : "START RECORDING",
                      systemImage: audio.isRecording ? "stop.circle.fill" : "record.circle")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(audio.isRecording ? LiveListenPalette.red.opacity(0.13) : secondary.opacity(0.12),
                                in: RoundedRectangle(cornerRadius: 12))
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(
                        audio.isRecording ? LiveListenPalette.red.opacity(0.7) : secondary.opacity(0.25), lineWidth: 1))
                    .foregroundStyle(audio.isRecording ? LiveListenPalette.red : primary)
            }
            .buttonStyle(.plain)
            .disabled(!audio.isMonitoring)
            if !audio.isMonitoring && !audio.isRecording {
                Text("Start monitoring before recording.")
                    .font(.system(size: 10))
                    .foregroundStyle(secondary)
            }
            if audio.recordings.isEmpty {
                Text("Your recordings will appear here and remain on this iPhone until you delete or export them.")
                    .font(.system(size: 11))
                    .foregroundStyle(secondary)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                ForEach(audio.recordings) { recording in recordingRow(recording) }
            }
            Text("Files are stored locally in LiveListen. Export anything you want to keep before deleting the app.")
                .font(.system(size: 9))
                .foregroundStyle(secondary)
        }
        .padding(17)
        .background(panel, in: RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(secondary.opacity(0.22), lineWidth: 1))
    }

    private func recordingRow(_ recording: AudioMonitor.Recording) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 9) {
                Image(systemName: "waveform").foregroundStyle(secondary)
                VStack(alignment: .leading, spacing: 3) {
                    Text(recording.title)
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .lineLimit(1)
                        .foregroundStyle(primary)
                    Text(recording.date.formatted(date: .abbreviated, time: .shortened))
                        .font(.system(size: 9))
                        .foregroundStyle(secondary)
                }
                Spacer(minLength: 4)
                Button { audio.playRecording(recording) } label: {
                    Image(systemName: "play.fill").frame(width: 30, height: 34)
                }
                .disabled(audio.isMonitoring)
                ShareLink(item: recording.url) {
                    Image(systemName: "square.and.arrow.up").frame(width: 30, height: 34)
                }
                Button {
                    recordingToDelete = recording
                    showDeleteConfirmation = true
                } label: {
                    Image(systemName: "trash").frame(width: 30, height: 34)
                }
                .foregroundStyle(LiveListenPalette.red)
            }
            Button {
                Task {
                    transcribingID = recording.id
                    let text = await audio.transcribe(recording)
                    transcribingID = nil
                    transcriptionText = text
                }
            } label: {
                HStack(spacing: 6) {
                    if transcribingID == recording.id { ProgressView().scaleEffect(0.7) }
                    Image(systemName: "text.alignleft")
                    Text(transcribingID == recording.id ? "TRANSCRIBING…" : "TRANSCRIBE")
                }
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundStyle(secondary)
            }
            .disabled(transcribingID != nil || audio.isMonitoring)
        }
        .padding(11)
        .background(background.opacity(dark ? 0.55 : 0.65), in: RoundedRectangle(cornerRadius: 12))
    }

    private var settingsSheet: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker("Theme", selection: $appearance) {
                        Text("Dark").tag("dark")
                        Text("Light").tag("light")
                        Text("System").tag("system")
                    }
                    .pickerStyle(.segmented)
                }
                Section("Privacy") {
                    Text("LiveListen records only when you press the recording control. Recordings remain in this app's local storage unless you choose to share them.")
                    Text("Transcription starts only when you tap Transcribe. On-device recognition is requested when the installed language model supports it.")
                }
                Section("About") {
                    LabeledContent("Created by", value: "Hatem Dardour")
                    LabeledContent("Version", value: "1.1.0")
                    Text("Independent open-source project. Copyright © 2026 Hatem Dardour. MIT License.")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { showSettings = false }
                }
            }
        }
    }

    private var footer: some View {
        VStack(spacing: 7) {
            Text("HEADPHONES RECOMMENDED  /  LOW VOLUME FIRST")
                .font(.system(size: 8, weight: .medium, design: .monospaced))
                .tracking(0.45)
                .foregroundStyle(secondary)
            Text("CREATED BY HATEM DARDOUR")
                .font(.system(size: 8, weight: .bold, design: .monospaced))
                .tracking(1.1)
                .foregroundStyle(secondary.opacity(0.8))
        }
        .padding(.top, 3)
    }

    private func sectionLabel(_ number: String, _ title: String) -> some View {
        HStack(spacing: 7) {
            Text(number).foregroundStyle(secondary.opacity(0.8))
            Text("/").foregroundStyle(secondary.opacity(0.45))
            Text(title).foregroundStyle(secondary)
        }
        .font(.system(size: 9, weight: .bold, design: .monospaced))
        .tracking(0.9)
    }
}
