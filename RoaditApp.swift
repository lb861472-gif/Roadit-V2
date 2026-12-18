import SwiftUI
import SwiftData

@main
@MainActor
struct RoaditApp: App {
    let container: ModelContainer
    @StateObject private var car: CarConnectionMonitor
    @StateObject private var tracker: DriveTracker
    @StateObject private var cameras: CameraRepository
    @StateObject private var voice: RoaditVoiceService

    init() {
        let container = try! ModelContainer(for: Vehicle.self, Drive.self)
        let c = CarConnectionMonitor()
        let t = DriveTracker(car: c)
        let repo = CameraRepository()
        let assistant = RoaditVoiceService()
        assistant.attach(context: container.mainContext)
        t.onDrivingStateChanged = { [weak assistant] driving in
            Task { @MainActor in assistant?.drivingStateChanged(driving) }
        }
        // Attach here (not in .task) so tracking also works when iOS relaunches the app in the background.
        t.attach(context: container.mainContext)
        t.requestPermissions()
        Task {
            await repo.load()
            t.alerts.cameras = repo.cameras
        }
        self.container = container
        _car = StateObject(wrappedValue: c)
        _tracker = StateObject(wrappedValue: t)
        _cameras = StateObject(wrappedValue: repo)
        _voice = StateObject(wrappedValue: assistant)
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(car)
                .environmentObject(tracker)
                .environmentObject(cameras)
                .environmentObject(voice)
                .modelContainer(container)
                .preferredColorScheme(.dark)
        }
    }
}
