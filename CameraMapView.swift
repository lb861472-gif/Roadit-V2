import SwiftUI
import MapKit
import SwiftData

struct CameraMapView: View {
    @EnvironmentObject private var repo: CameraRepository
    @EnvironmentObject private var tracker: DriveTracker
    @Query(sort: \Vehicle.createdAt) private var vehicles: [Vehicle]
    @AppStorage("defaultVehicleID") private var defaultVehicleID = ""
    @AppStorage("mapStyle") private var mapStyleRaw = MapStyleOption.standard.rawValue
    @State private var selected: TrafficCamera?
    @State private var position: MapCameraPosition = .userLocation(fallback: .automatic)

    private var activeVehicle: Vehicle? { tracker.currentDrive?.vehicle ?? vehicles.first { $0.id.uuidString == defaultVehicleID } }

    var body: some View {
        Map(position: $position) {
            UserAnnotation()
            if tracker.liveCoordinates.count > 1 {
                MapPolyline(coordinates: tracker.liveCoordinates).stroke(Theme.accent, lineWidth: 5)
            }
            if tracker.state == .driving, let coordinate = tracker.liveCoordinates.last {
                Annotation("Roadit • \(activeVehicle?.name ?? "Your car")", coordinate: coordinate, anchor: .center) {
                    VStack(spacing: 2) {
                        Image(systemName: "car.side.fill").font(.title2).foregroundStyle(Color(hex: activeVehicle?.colorHex ?? Theme.accent.hexString))
                            .padding(8).background(.black.opacity(0.82), in: Circle())
                        Text(activeVehicle.map { "\($0.year) \($0.make) \($0.model)" } ?? "Driving")
                            .font(.caption2.bold()).foregroundStyle(.white).padding(.horizontal, 6).padding(.vertical, 3)
                            .background(.black.opacity(0.75), in: Capsule())
                    }
                }
            }
            ForEach(repo.cameras) { cam in
                Annotation(cam.name, coordinate: cam.coordinate) {
                    Button { selected = cam } label: {
                        Image(systemName: "video.fill").font(.caption).foregroundStyle(.white)
                            .padding(8).background(Theme.accent, in: Circle())
                    }
                }
            }
        }
        .mapStyle((MapStyleOption(rawValue: mapStyleRaw) ?? .standard).style)
        .overlay(alignment: .top) { if tracker.state == .driving { Label("LIVE DRIVE • \(Fmt.miles(tracker.liveDistanceMeters))", systemImage: "location.fill").font(.caption.bold()).padding(10).background(.ultraThinMaterial, in: Capsule()).padding(.top, 12) } }
        .sheet(item: $selected) { cam in
            CameraDetailSheet(camera: cam).presentationDetents([.medium])
        }
    }
}

struct CameraDetailSheet: View {
    let camera: TrafficCamera
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(camera.name).font(.title3.bold())
            if let url = camera.snapshotURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let img): img.resizable().scaledToFit()
                    case .failure: Label("Snapshot unavailable", systemImage: "exclamationmark.triangle")
                    default: ProgressView()
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 160)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            } else {
                Label("No snapshot for this camera", systemImage: "video.slash")
                    .foregroundStyle(Theme.secondary)
            }
            Text("Source: \(camera.source)").font(.caption).foregroundStyle(Theme.secondary)
            if let t = camera.updatedAt {
                Text("Updated \(t.formatted(.relative(presentation: .named)))").font(.caption).foregroundStyle(Theme.secondary)
            }
            Spacer()
        }
        .padding()
    }
}
