import Foundation
import Combine
import SwiftData

@MainActor
final class RoaditVoiceService: ObservableObject {
    @Published private(set) var isReadyForDrive = false
    @Published private(set) var lastAnswer = "Ask me about your Roadit driving history."
    let recognition = RoaditSpeechRecognition()
    let drivingMode = RoaditDrivingMode()
    private let ai = RoaditAIService()
    private var context: ModelContext?

    func attach(context: ModelContext) { self.context = context }
    func drivingStateChanged(_ driving: Bool) { drivingMode.update(isDriving: driving); isReadyForDrive = driving }
    func ask(_ text: String) {
        guard let context else { lastAnswer = "Roadit data isn't available yet."; return }
        let answer = ai.answer(text, context: context)
        lastAnswer = answer
        RoaditSpeechOutput.shared.speak(answer)
    }
    func stopImmediately() { recognition.stop(); RoaditSpeechOutput.shared.stopImmediately() }
}
