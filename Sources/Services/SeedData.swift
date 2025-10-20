import Foundation
import SwiftData

enum SeedData {
    static func seedIfNeeded(container: ModelContainer) {
        Task { @MainActor in
            let context = container.mainContext
            let fetch = FetchDescriptor<Place>()
            let existing = try? context.fetch(fetch)
            if let existing, !existing.isEmpty { return }

            let sample1 = Place(title: "Trilobite Ridge", notes: "Abundant trilobite fragments.", latitude: 39.7392, longitude: -104.9903, visitedAt: Calendar.current.date(byAdding: .day, value: -12, to: Date())!, category: .fossil_site, geologicalPeriod: .Cambrian)
            let sample2 = Place(title: "Museum Archive", notes: "Reference specimens.", latitude: 34.0522, longitude: -118.2437, visitedAt: Calendar.current.date(byAdding: .day, value: -200, to: Date())!, category: .museum, geologicalPeriod: .Quaternary)
            context.insert(sample1)
            context.insert(sample2)
            try? context.save()
        }
    }
}
