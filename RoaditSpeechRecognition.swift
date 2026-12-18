import Foundation
import Speech
import AVFoundation
import Combine

/// Foreground-only speech capture. iOS does not permit a location event to silently
/// start microphone capture while the app is suspended.
@MainActor
final class RoaditSpeechRecognition: ObservableObject {
    @Published private(set) var isListening = false
    @Published private(set) var transcript = ""
    @Published private(set) var authorization: SFSpeechRecognizerAuthorizationStatus = SFSpeechRecognizer.authorizationStatus()
    @Published var errorMessage: String?

    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private let engine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?

    func requestPermissions() async -> Bool {
        let mic = await AVAudioApplication.requestRecordPermission()
        guard mic else { errorMessage = "Microphone permission is required for voice input."; return false }
        let status = await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0) }
        }
        authorization = status
        guard status == .authorized else { errorMessage = "Speech recognition permission was not granted."; return false }
        return true
    }

    func start() async {
        guard !isListening else { return }
        guard await requestPermissions(), let recognizer, recognizer.isAvailable else { return }
        do {
            stop()
            try RoaditAudioSessionManager.shared.prepareForSpeechInput()
            let req = SFSpeechAudioBufferRecognitionRequest()
            req.shouldReportPartialResults = true
            request = req
            let input = engine.inputNode
            let format = input.outputFormat(forBus: 0)
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in req.append(buffer) }
            engine.prepare()
            try engine.start()
            isListening = true
            task = recognizer.recognitionTask(with: req) { [weak self] result, error in
                Task { @MainActor in
                    if let result { self?.transcript = result.bestTranscription.formattedString }
                    if let error { self?.errorMessage = error.localizedDescription; self?.stop() }
                }
            }
        } catch { errorMessage = error.localizedDescription; stop() }
    }

    func stop() {
        if engine.isRunning { engine.stop() }
        engine.inputNode.removeTap(onBus: 0)
        request?.endAudio(); task?.cancel()
        request = nil; task = nil; isListening = false
        RoaditAudioSessionManager.shared.deactivate()
    }
}
