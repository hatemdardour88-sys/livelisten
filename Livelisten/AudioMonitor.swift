import AVFoundation
import Combine
import Foundation

@MainActor
final class AudioMonitor: ObservableObject {
    @Published private(set) var isMonitoring = false
    @Published private(set) var isRecording = false
    @Published private(set) var isPlayingRecording = false
    @Published private(set) var latestRecordingURL: URL?
    @Published private(set) var errorMessage: String?
    @Published var gain: Double = 1.0 { didSet { updateGain() } }
    @Published var voiceFocusEnabled = false

    private let engine = AVAudioEngine()
    private let gainUnit = AVAudioUnitEQ(numberOfBands: 1)
    private var graphConfigured = false
    private var recordingFile: AVAudioFile?
    private var recordingURL: URL?
    private var tapInstalled = false
    private var audioPlayer: AVAudioPlayer?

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
            stopPlayback()
            try configureAudioSession()
            let input = engine.inputNode
            let format = input.outputFormat(forBus: 0)
            guard format.sampleRate > 0, format.channelCount > 0 else {
                throw AudioMonitorError.inputUnavailable
            }

            if !graphConfigured {
                engine.attach(gainUnit)
                engine.connect(input, to: gainUnit, format: format)
                engine.connect(gainUnit, to: engine.mainMixerNode, format: format)
                graphConfigured = true
            }

            try input.setVoiceProcessingEnabled(voiceFocusEnabled)
            updateGain()
            try engine.start()
            isMonitoring = true
        } catch {
            engine.stop()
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
        if tapInstalled {
            engine.inputNode.removeTap(onBus: 0)
            tapInstalled = false
        }
        recordingFile = nil
        isRecording = false
        if let url = recordingURL { latestRecordingURL = url }
        recordingURL = nil
    }

    func playLatestRecording() {
        guard !isMonitoring, let url = latestRecordingURL else {
            errorMessage = "Stop live monitoring before playing a recording."
            return
        }
        do {
            stopPlayback()
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.prepareToPlay()
            isPlayingRecording = audioPlayer?.play() ?? false
            if !isPlayingRecording { errorMessage = "The recording could not be played." }
        } catch {
            errorMessage = "Could not play recording: \(error.localizedDescription)"
        }
    }

    func stopPlayback() {
        audioPlayer?.stop()
        audioPlayer = nil
        isPlayingRecording = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    func deleteLatestRecording() {
        guard let url = latestRecordingURL else { return }
        stopPlayback()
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

    /// `.allowBluetoothHFP` only exists in the Xcode 26 SDK (Swift 6.2). Older
    /// toolchains (Xcode 16.x) only know the identical, older name `.allowBluetooth`.
    private static var bluetoothInputOption: AVAudioSession.CategoryOptions {
        #if compiler(>=6.2)
        return .allowBluetoothHFP
        #else
        return .allowBluetooth
        #endif
    }

    private func configureAudioSession() throws {
        let session = AVAudioSession.sharedInstance()
        let options: AVAudioSession.CategoryOptions = [Self.bluetoothInputOption, .allowBluetoothA2DP, .mixWithOthers]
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
