import ActivityKit
import Foundation

@MainActor
final class RoaditLiveActivityManager {
    private var activity: Activity<RoaditLiveActivityAttributes>?

    func start(vehicleName: String) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        if let existing = Activity<RoaditLiveActivityAttributes>.activities.first { activity = existing; return }
        let attributes = RoaditLiveActivityAttributes(startedAt: Date())
        let state = RoaditLiveActivityAttributes.ContentState(distanceMiles: 0, elapsedMinutes: 0, vehicleName: vehicleName, isDriving: true)
        do {
            activity = try Activity.request(attributes: attributes, content: ActivityContent(state: state, staleDate: nil), pushType: nil)
        } catch { /* Live Activities are optional; trip recording remains unaffected. */ }
    }

    func update(distanceMeters: Double, startedAt: Date, vehicleName: String) {
        guard let activity else { return }
        let state = RoaditLiveActivityAttributes.ContentState(
            distanceMiles: distanceMeters / 1609.344,
            elapsedMinutes: max(0, Int(Date().timeIntervalSince(startedAt) / 60)),
            vehicleName: vehicleName, isDriving: true)
        Task { await activity.update(ActivityContent(state: state, staleDate: Date().addingTimeInterval(120))) }
    }

    func end(distanceMeters: Double, startedAt: Date, vehicleName: String) {
        guard let activity else { return }
        let state = RoaditLiveActivityAttributes.ContentState(distanceMiles: distanceMeters / 1609.344,
            elapsedMinutes: max(0, Int(Date().timeIntervalSince(startedAt) / 60)), vehicleName: vehicleName, isDriving: false)
        Task { await activity.end(ActivityContent(state: state, staleDate: nil), dismissalPolicy: .after(Date().addingTimeInterval(30))) }
        self.activity = nil
    }
}
