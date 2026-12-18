import SwiftUI
import SwiftData

struct RoaditAssistantView: View {
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var voice: RoaditVoiceService
    @EnvironmentObject private var tracker: DriveTracker
    @State private var prompt = ""
    @State private var showPermissionInfo = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 18) {
                VStack(spacing: 10) {
                    ZStack {
                        Circle().fill(Theme.accent.opacity(0.14)).frame(width: 150, height: 150)
                        Circle().stroke(Theme.accent.opacity(0.35), lineWidth: 2).frame(width: 126, height: 126)
                        Image(systemName: voice.recognition.isListening ? "waveform" : "waveform.circle.fill")
                            .font(.system(size: 58, weight: .light)).foregroundStyle(Theme.accent)
                            .symbolEffect(.pulse, isActive: voice.recognition.isListening)
                    }
                    Text(voice.recognition.isListening ? "Listening" : (tracker.state == .driving ? "Driving Mode Ready" : "Roadit Assistant"))
                        .font(.title2.bold())
                    Text(voice.recognition.isListening ? "Speak naturally. Tap stop to end listening." : "Voice input starts only after you tap the microphone.")
                        .font(.caption).foregroundStyle(Theme.secondary).multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity).padding(.vertical, 22).glassCard()

                if !voice.recognition.transcript.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("YOU SAID").font(.caption.bold()).foregroundStyle(Theme.secondary)
                        Text(voice.recognition.transcript)
                        Button("Ask Roadit") { voice.ask(voice.recognition.transcript); voice.recognition.stop() }
                            .buttonStyle(.borderedProminent).tint(Theme.accent)
                    }.frame(maxWidth: .infinity, alignment: .leading).glassCard()
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text("ROADIT AI").font(.caption.bold()).foregroundStyle(Theme.secondary)
                    Text(voice.lastAnswer).foregroundStyle(.white)
                }.frame(maxWidth: .infinity, alignment: .leading).glassCard()

                HStack(spacing: 12) {
                    Button { Task { await voice.recognition.start() } } label: {
                        Label("Listen", systemImage: "mic.fill").frame(maxWidth: .infinity).padding(.vertical, 12)
                    }.buttonStyle(.borderedProminent).tint(Theme.accent).disabled(voice.recognition.isListening)
                    Button { voice.stopImmediately() } label: {
                        Label("Stop", systemImage: "stop.fill").frame(maxWidth: .infinity).padding(.vertical, 12)
                    }.buttonStyle(.bordered).tint(.white)
                }
                HStack {
                    TextField("Type a question…", text: $prompt).textFieldStyle(.roundedBorder)
                    Button { voice.ask(prompt); prompt = "" } label: { Image(systemName: "arrow.up.circle.fill").font(.title).foregroundStyle(Theme.accent) }
                        .disabled(prompt.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                Spacer(minLength: 0)
                Text("Roadit never starts microphone capture automatically. Driving detection can prepare the assistant, but iOS requires a user-visible foreground action to begin speech capture.")
                    .font(.caption2).foregroundStyle(Theme.secondary).multilineTextAlignment(.center)
            }
            .padding().screenBackground().navigationTitle("Roadit AI")
            .onAppear { voice.attach(context: context) }
            .onDisappear { voice.stopImmediately() }
            .alert("Microphone access", isPresented: Binding(get: { voice.recognition.errorMessage != nil }, set: { if !$0 { voice.recognition.errorMessage = nil } })) {
                Button("OK", role: .cancel) { voice.recognition.errorMessage = nil }
            } message: { Text(voice.recognition.errorMessage ?? "") }
        }
    }
}
