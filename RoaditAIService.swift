import Foundation
import SwiftData

/// Deterministic first-stage assistant: answers only from saved Roadit records.
/// Replace/extend this protocol-backed service with an LLM provider in a later stage.
@MainActor
final class RoaditAIService {
    func answer(_ prompt: String, context: ModelContext) -> String {
        let drives = (try? context.fetch(FetchDescriptor<Drive>(sortBy: [SortDescriptor(\.startDate, order: .reverse)]))) ?? []
        let completed = drives.filter { $0.endDate != nil }
        let total = completed.reduce(0.0) { $0 + $1.distanceMeters }
        let lower = prompt.lowercased()
        if lower.contains("car") || lower.contains("vehicle") {
            let vehicles = (try? context.fetch(FetchDescriptor<Vehicle>())) ?? []
            let defaultID = UserDefaults.standard.string(forKey: "defaultVehicleID") ?? ""
            guard let v = vehicles.first(where: { $0.id.uuidString == defaultID }) ?? vehicles.first else { return "Add a vehicle in your Garage to see its saved mileage." }
            return "Your selected vehicle is the \(v.year) \(v.make) \(v.model). Roadit has associated \(Fmt.miles(v.totalMeters)) with it."
        }
        if lower.contains("this week") || lower.contains("weekly") {
            let start = Calendar.current.dateInterval(of: .weekOfYear, for: Date())?.start ?? .distantPast
            let miles = completed.filter { $0.startDate >= start }.reduce(0.0) { $0 + $1.distanceMeters } / 1609.344
            return String(format: "You've driven %.1f miles this week across %d completed drives.", miles, completed.filter { $0.startDate >= start }.count)
        }
        if lower.contains("longest") {
            guard let d = completed.max(by: { $0.distanceMeters < $1.distanceMeters }) else { return "You don't have a completed drive saved yet." }
            return "Your longest saved drive was \(Fmt.miles(d.distanceMeters)), on \(d.startDate.formatted(date: .abbreviated, time: .omitted))."
        }
        if lower.contains("average") || lower.contains("avg") {
            guard !completed.isEmpty else { return "You don't have enough saved drives to calculate an average yet." }
            return String(format: "Your average completed drive is %.1f miles.", total / Double(completed.count) / 1609.344)
        }
        if lower.contains("how far") || lower.contains("miles") || lower.contains("total") {
            return String(format: "Your saved completed drives add up to %.1f miles across %d trips.", total / 1609.344, completed.count)
        }
        if lower.contains("last drive") || lower.contains("summarize") {
            guard let d = completed.first else { return "You don't have a completed drive saved yet." }
            return "Your last saved drive was \(Fmt.miles(d.distanceMeters)) over \(Fmt.duration(d.duration)), starting \(d.startDate.formatted(date: .abbreviated, time: .shortened))."
        }
        return "I can answer questions about your saved mileage, this week's drives, average distance, longest drive, last trip, and garage vehicles."
    }
}
