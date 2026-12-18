import Foundation

/// Live camera source for the official Ohio OHGO Public API.
struct OHGOCameraSource: CameraSource {
    let name = "ODOT OHGO"
    private let keyStore = OHGOKeyStore()

    func fetchCameras() async throws -> [TrafficCamera] {
        guard let key = keyStore.key, !key.isEmpty else { return [] }
        var request = URLRequest(url: URL(string: "https://publicapi.ohgo.com/api/v1/cameras")!)
        request.setValue("APIKEY \(key)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 20
        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { throw URLError(.badServerResponse) }
        let root = try JSONSerialization.jsonObject(with: data)
        let records = Self.findCameraRecords(root)
        return records.compactMap { item in
            guard let id = Self.string(item, ["Id", "id"]),
                  let lat = Self.double(item, ["Latitude", "latitude"]),
                  let lon = Self.double(item, ["Longitude", "longitude"]) else { return nil }
            let location = Self.string(item, ["Location", "location"]) ?? "ODOT camera"
            let desc = Self.string(item, ["Description", "description"]) ?? location
            let views = (item["CameraViews"] ?? item["cameraViews"]) as? [[String: Any]] ?? []
            let view = views.first
            let imageString = view.flatMap { Self.string($0, ["LargeUrl", "largeUrl", "SmallUrl", "smallUrl"]) }
            let imageURL = imageString.flatMap(URL.init(string:))
            let route = view.flatMap { Self.string($0, ["MainRoute", "mainRoute"]) } ?? location
            return TrafficCamera(id: id, name: "\(route) • \(location)", street: route,
                                 latitude: lat, longitude: lon, snapshotURL: imageURL,
                                 source: name, updatedAt: Date())
        }
    }

    private static func findCameraRecords(_ value: Any) -> [[String: Any]] {
        if let dict = value as? [String: Any] {
            if double(dict, ["Latitude", "latitude"]) != nil && double(dict, ["Longitude", "longitude"]) != nil { return [dict] }
            return dict.values.flatMap { findCameraRecords($0) }
        }
        if let array = value as? [Any] { return array.flatMap { findCameraRecords($0) } }
        return []
    }
    private static func string(_ d: [String: Any], _ keys: [String]) -> String? {
        for k in keys { if let s = d[k] as? String, !s.isEmpty { return s } }
        return nil
    }
    private static func double(_ d: [String: Any], _ keys: [String]) -> Double? {
        for k in keys { if let n = d[k] as? NSNumber { return n.doubleValue } }
        return nil
    }
}
