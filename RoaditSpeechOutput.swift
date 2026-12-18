import Foundation

final class RoaditSpeechOutput {
    static let shared = RoaditSpeechOutput()
    private init() {}
    func speak(_ text: String) { SpeechService.shared.speak(text) }
    func stopImmediately() { SpeechService.shared.stopImmediately() }
}
