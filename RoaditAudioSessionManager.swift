import AVFoundation

final class RoaditAudioSessionManager {
    static let shared = RoaditAudioSessionManager()
    private let session = AVAudioSession.sharedInstance()
    private init() {}

    func prepareForSpeechInput() throws {
        try session.setCategory(.playAndRecord, mode: .spokenAudio,
                               options: [.allowBluetooth, .allowBluetoothA2DP, .defaultToSpeaker, .duckOthers])
        try session.setActive(true, options: .notifyOthersOnDeactivation)
    }

    func prepareForSpeechOutput() {
        try? session.setCategory(.playback, mode: .voicePrompt, options: [.mixWithOthers, .duckOthers])
        try? session.setActive(true)
    }

    func deactivate() {
        try? session.setActive(false, options: .notifyOthersOnDeactivation)
    }
}
