import AppIntents

struct OpenRoaditAssistantIntent: AppIntent {
    static var title: LocalizedStringResource = "Open Roadit Assistant"
    static var description = IntentDescription("Open Roadit so you can ask about your driving history.")
    static var openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult & ProvidesDialog {
        .result(dialog: "Roadit is ready. Start a voice interaction in the app when it is safe to do so.")
    }
}

struct RoaditShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: OpenRoaditAssistantIntent(), phrases: ["Open Roadit Assistant in \\(.applicationName)"], shortTitle: "Roadit Assistant", systemImageName: "waveform")
    }
}
