import ActivityKit
import Foundation

struct RoaditLiveActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        var distanceMiles: Double
        var elapsedMinutes: Int
        var vehicleName: String
        var isDriving: Bool
    }
    var startedAt: Date
}
