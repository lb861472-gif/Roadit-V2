import AVFoundation

/// Speaks alerts through whatever audio route is active (your car's Bluetooth), ducking music briefly.
final class SpeechService: NSObject, AVSpeechSynthesizerDelegate {
    static let shared = SpeechService()
    private let synth = AVSpeechSynthesizer()
    private let session = AVAudioSession.sharedInstance()

    override init() {
        super.init()
        synth.delegate = self
    }

    func stopImmediately() { synth.stopSpeaking(at: .immediate) }

    func speak(_ text: String) {
        synth.stopSpeaking(at: .immediate)
        RoaditAudioSessionManager.shared.prepareForSpeechOutput()
        let u = AVSpeechUtterance(string: text)
        u.voice = AVSpeechSynthesisVoice(language: "en-US")
        u.rate = AVSpeechUtteranceDefaultSpeechRate
        synth.speak(u)
    }

    func speechSynthesizer(_ s: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        guard !s.isSpeaking else { return }
        // Drop ducking but stay active so route-change monitoring keeps working.
        try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
    }
}
