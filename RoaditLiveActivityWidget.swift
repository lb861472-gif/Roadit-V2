import ActivityKit
import SwiftUI
import WidgetKit

@main
struct RoaditLiveActivityBundle: WidgetBundle {
    var body: some Widget { RoaditLiveActivityWidget() }
}

struct RoaditLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: RoaditLiveActivityAttributes.self) { context in
            HStack(spacing: 12) {
                Image(systemName: "car.side.fill").font(.title2).foregroundStyle(.blue)
                VStack(alignment: .leading, spacing: 3) {
                    Text(context.state.isDriving ? "Roadit • Driving" : "Drive complete").font(.headline)
                    Text(context.state.vehicleName).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 3) {
                    Text(String(format: "%.1f mi", context.state.distanceMiles)).font(.title3.bold())
                    Text("\(context.state.elapsedMinutes) min").font(.caption).foregroundStyle(.secondary)
                }
            }.padding()
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) { Image(systemName: "car.side.fill").foregroundStyle(.blue) }
                DynamicIslandExpandedRegion(.trailing) { Text(String(format: "%.1f mi", context.state.distanceMiles)).font(.headline) }
                DynamicIslandExpandedRegion(.bottom) { Text(context.state.vehicleName).font(.caption).foregroundStyle(.secondary) }
            } compactLeading: {
                Image(systemName: "car.side.fill")
            } compactTrailing: {
                Text(String(format: "%.1f", context.state.distanceMiles))
            } minimal: {
                Image(systemName: "car.side.fill")
            }
        }
    }
}
