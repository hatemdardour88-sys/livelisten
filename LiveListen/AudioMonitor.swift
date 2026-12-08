import AVFoundation
import Combine
import Foundation
import Speech

@MainActor
final class AudioMonitor: ObservableObject {
    enum MicrophonePosition: String, CaseIterable, Identifiable {
        case back, front
        var id: String { rawValue }
        var title: String { self == .back ? "Back microphone" : "Front microphone" }
    }

    struct Recording: Identifiable {
        let url: URL
        let date: Date
        var id: String { url.lastPathComponent }
        var title: String { url.deletingPathExtension().lastPathComponent }
    }

    @Published private(set) var isMonitoring = false
    @Published private(set) var isRecording = false
    @Published private(set) var isPlayingRecording = false
    @Published private(set) var recordings: [Recording] = []
    @Published private(set) var errorMessage: String?
    @Published private(set) var actualMicrophoneDescription = "Back microphone"
    @Published var gain: Double = 1.0 { didSet { updateGain() } }
    @Published var microphonePosition: MicrophonePosition = .back

    private let engine = AVAudioEngine()
    private let gainUnit = AVAudioUnitEQ(numberOfBands: 1)
    private var graphConfigured = false
    private var recordingFile: AVAudioFile?
    private var tapInstalled = false
    private var audioPlayer: AVAudioPlayer?
    private var speechTask: SFSpeechRecognitionTask?

    var recordingsDirectory: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Recordings", isDirectory: true)
    }

    init() { refreshRecordings() }

    func clearError() { errorMessage = nil }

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
            try selectBuiltInMicrophone()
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

    func setMicrophonePosition(_ position: MicrophonePosition) async {
        guard microphonePosition != position else { return }
        let wasMonitoring = isMonitoring
        if wasMonitoring { stopMonitoring() }
        microphonePosition = position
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
        refreshRecordings()
    }

    func refreshRecordings() {
        do {
            try FileManager.default.createDirectory(at: recordingsDirectory, withIntermediateDirectories: true)
            let urls = try FileManager.default.contentsOfDirectory(
                at: recordingsDirectory,
                includingPropertiesForKeys: [.creationDateKey, .contentModificationDateKey],
                options: [.skipsHiddenFiles]
            ).filter { ["caf", "m4a", "wav", "aif"].contains($0.pathExtension.lowercased()) }
            recordings = urls.map { url in
                let values = try? url.resourceValues(forKeys: [.creationDateKey, .contentModificationDateKey])
                return Recording(url: url, date: values?.creationDate ?? values?.contentModificationDate ?? Date())
            }.sorted { $0.date > $1.date }
        } catch {
            errorMessage = "Could not load recordings: \(error.localizedDescription)"
        }
    }

    func playRecording(_ recording: Recording) {
        guard !isMonitoring else {
            errorMessage = "Stop live monitoring before playing a recording."
            return
        }
        do {
            stopPlayback()
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
            audioPlayer = try AVAudioPlayer(contentsOf: recording.url)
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
        speechTask?.cancel()
        speechTask = nil
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    func deleteRecording(_ recording: Recording) {
        stopPlayback()
        do {
            try FileManager.default.removeItem(at: recording.url)
            refreshRecordings()
        } catch {
            errorMessage = "Could not delete recording: \(error.localizedDescription)"
        }
    }

    func transcribe(_ recording: Recording) async -> String {
        guard !isMonitoring else { return "Stop live monitoring before transcribing." }
        let status = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0) }
        }
        guard status == .authorized else { return "Speech recognition permission was not granted." }
        guard let recognizer = SFSpeechRecognizer(), recognizer.isAvailable else {
            return "Speech recognition is currently unavailable for this language or device."
        }
        return await withCheckedContinuation { continuation in
            let request = SFSpeechURLRecognitionRequest(url: recording.url)
            request.shouldReportPartialResults = false
            if recognizer.supportsOnDeviceRecognition { request.requiresOnDeviceRecognition = true }
            var didFinish = false
            speechTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
                guard !didFinish else { return }
                if let result, result.isFinal {
                    didFinish = true
                    continuation.resume(returning: result.bestTranscription.formattedString)
                    Task { @MainActor in self?.speechTask = nil }
                } else if let error {
                    didFinish = true
                    continuation.resume(returning: "Transcription failed: \(error.localizedDescription)")
                    Task { @MainActor in self?.speechTask = nil }
                }
            }
        }
    }

    private func selectBuiltInMicrophone() throws {
        let session = AVAudioSession.sharedInstance()
        guard let builtIn = session.availableInputs?.first(where: { $0.portType == .builtInMic }) else {
            actualMicrophoneDescription = "Built-in microphone unavailable"
            throw AudioMonitorError.inputUnavailable
        }
        try session.setPreferredInput(builtIn)
        let wanted: AVAudioSession.Orientation = microphonePosition == .back ? .back : .front
        if let source = builtIn.dataSources?.first(where: { $0.orientation == wanted }) {
            try builtIn.setPreferredDataSource(source)
            actualMicrophoneDescription = microphonePosition.title
        } else {
            actualMicrophoneDescription = "Default built-in mic (requested position unavailable)"
        }
    }

    private func updateGain() {
        gainUnit.globalGain = Float(20.0 * log10(min(max(gain, 1.0), 5.0)))
    }

    private func configureAudioSession() throws {
        let session = AVAudioSession.sharedInstance()
        // A2DP is output-only. HFP input is deliberately not enabled.
        try session.setCategory(.playAndRecord, mode: .default, options: [.allowBluetoothA2DP, .mixWithOthers])
        try session.setActive(true)
    }

    private func requestMicrophonePermission() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { continuation.resume(returning: $0) }
        }
    }
}

private enum AudioMonitorError: LocalizedError {
    case inputUnavailable
    var errorDescription: String? { "No compatible built-in microphone input is currently available." }
}
