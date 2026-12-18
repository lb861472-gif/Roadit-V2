import Foundation
import Combine

/// Represents Roadit's automatic driving-mode readiness; it never starts microphone capture.
final class RoaditDrivingMode: ObservableObject {
    @Published private(set) var isActive = false
    @Published private(set) var assistantReady = false

    func update(isDriving: Bool) {
        isActive = isDriving
        assistantReady = isDriving
    }
}
