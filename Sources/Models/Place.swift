import Foundation
import SwiftData

@Model
final class Place {
    @Attribute(.unique) var id: UUID
    var title: String
    var notes: String?
    var latitude: Double
    var longitude: Double
    var visitedAt: Date
    var category: PlaceCategory
    var geologicalPeriod: GeologicalPeriod
    var photos: [PhotoAsset]

    init(id: UUID = UUID(),
         title: String,
         notes: String? = nil,
         latitude: Double,
         longitude: Double,
         visitedAt: Date,
         category: PlaceCategory,
         geologicalPeriod: GeologicalPeriod,
         photos: [PhotoAsset] = []) {
        self.id = id
        self.title = title
        self.notes = notes
        self.latitude = latitude
        self.longitude = longitude
        self.visitedAt = visitedAt
        self.category = category
        self.geologicalPeriod = geologicalPeriod
        self.photos = photos
    }
}

extension Place {
    var coordinate: (lat: Double, lon: Double) { (latitude, longitude) }
}

extension Place: Identifiable {}

extension Place: Hashable {
    static func == (lhs: Place, rhs: Place) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}
