import AVFoundation
import Combine
import Foundation

@MainActor
final class AudioMonitor: ObservableObject {
    @Published private(set) var isMonitoring = false
    @Published private(set) var isRecording = false
    @Published private(set) var latestRecordingURL: URL?
    @Published private(set) var errorMessage: String?
    @Published var gain: Double = 1.0 { didSet { updateGain() } }
    @Published var voiceFocusEnabled = false

    private let engine = AVAudioEngine()
    private let gainUnit = AVAudioUnitEQ(numberOfBands: 0)
    private var recordingFile: AVAudioFile?
    private var recordingURL: URL?
    private var tapInstalled = false

    var recordingsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Recordings", isDirectory: true)
    }

    func startMonitoring() async {
        guard !isMonitoring else { return }
        errorMessage = nil
        guard await requestMicrophonePermission() else {
            errorMessage = "Microphone access is off. Allow it in Settings to use LiveListen."
            return
        }
        do {
            try configureAudioSession()
            let input = engine.inputNode
            if voiceFocusEnabled { try input.setVoiceProcessingEnabled(true) }
            let format = input.outputFormat(forBus: 0)
            guard format.sampleRate > 0, format.channelCount > 0 else {
                throw AudioMonitorError.inputUnavailable
            }
            engine.attach(gainUnit)
            engine.connect(input, to: gainUnit, format: format)
            engine.connect(gainUnit, to: engine.mainMixerNode, format: format)
            updateGain()
            try engine.start()
            isMonitoring = true
        } catch {
            engine.stop()
            engine.reset()
            errorMessage = "Could not start audio: \(error.localizedDescription)"
        }
    }

    func stopMonitoring() {
        guard isMonitoring || engine.isRunning else { return }
        stopRecording()
        engine.stop()
        if tapInstalled {
            engine.inputNode.removeTap(onBus: 0)
            tapInstalled = false
        }
        engine.reset()
        isMonitoring = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    func setVoiceFocus(_ enabled: Bool) async {
        guard voiceFocusEnabled != enabled else { return }
        let wasMonitoring = isMonitoring
        if wasMonitoring { stopMonitoring() }
        voiceFocusEnabled = enabled
        if wasMonitoring { await startMonitoring() }
    }

    func startRecording() {
        guard isMonitoring, !isRecording else { return }
        do {
            try FileManager.default.createDirectory(at: recordingsDirectory, withIntermediateDirectories: true)
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
            let url = recordingsDirectory.appendingPathComponent("LiveListen-\(formatter.string(from: Date())).caf")
            let format = engine.inputNode.outputFormat(forBus: 0)
            recordingFile = try AVAudioFile(forWriting: url, settings: format.settings)
            recordingURL = url
            if !tapInstalled {
                engine.inputNode.installTap(onBus: 0, bufferSize: 2048, format: format) { [weak self] buffer, _ in
                    guard let self else { return }
                    do {
                        try self.recordingFile?.write(from: buffer)
                    } catch {
                        Task { @MainActor in
                            self.errorMessage = "Recording stopped: \(error.localizedDescription)"
                            self.stopRecording()
                        }
                    }
                }
                tapInstalled = true
            }
            isRecording = true
        } catch {
            recordingFile = nil
            recordingURL = nil
            errorMessage = "Could not create recording: \(error.localizedDescription)"
        }
    }

    func stopRecording() {
        guard isRecording || recordingFile != nil else { return }
        recordingFile = nil
        isRecording = false
        if let url = recordingURL { latestRecordingURL = url }
        recordingURL = nil
        if tapInstalled {
            engine.inputNode.removeTap(onBus: 0)
            tapInstalled = false
        }
    }

    func deleteLatestRecording() {
        guard let url = latestRecordingURL else { return }
        do {
            try FileManager.default.removeItem(at: url)
            latestRecordingURL = nil
        } catch {
            errorMessage = "Could not delete recording: \(error.localizedDescription)"
        }
    }

    private func updateGain() {
        let safeGain = min(max(gain, 1.0), 5.0)
        gainUnit.globalGain = Float(20.0 * log10(safeGain))
    }

    private func configureAudioSession() throws {
        let session = AVAudioSession.sharedInstance()
        let options: AVAudioSession.CategoryOptions = [.allowBluetoothHFP, .allowBluetoothA2DP, .mixWithOthers]
        try session.setCategory(.playAndRecord, mode: voiceFocusEnabled ? .voiceChat : .default, options: options)
        try session.setActive(true)
    }

    private func requestMicrophonePermission() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { granted in
                continuation.resume(returning: granted)
            }
        }
    }
}

private enum AudioMonitorError: LocalizedError {
    case inputUnavailable
    var errorDescription: String? { "No compatible microphone input is currently available." }
}
