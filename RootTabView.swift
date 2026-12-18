import SwiftUI

struct RootTabView: View {
    init() {
        let a = UITabBarAppearance()
        a.configureWithDefaultBackground()
        UITabBar.appearance().standardAppearance = a
        UITabBar.appearance().scrollEdgeAppearance = a
    }

    var body: some View {
        TabView {
            HomeView().tabItem { Label("Home", systemImage: "house.fill") }
            HistoryView().tabItem { Label("History", systemImage: "clock.arrow.circlepath") }
            GarageView().tabItem { Label("Garage", systemImage: "car.fill") }
            StatsView().tabItem { Label("Stats", systemImage: "chart.bar.fill") }
            CameraMapView().tabItem { Label("Cameras", systemImage: "video.fill") }
            RoaditAssistantView().tabItem { Label("Roadit AI", systemImage: "waveform") }
        }
        .tint(Theme.accent)
    }
}
