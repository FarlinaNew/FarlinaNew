import Foundation
import SwiftData
import CoreLocation

@Model
public final class Place {
    public var id: UUID
    public var title: String
    public var note: String?
    public var createdAt: Date
    public var latitude: Double
    public var longitude: Double
    public var category: PlaceCategory
    public var period: GeologicalPeriod?
    public var formation: String?
    public var lithology: Lithology?

    @Relationship(deleteRule: .cascade, inverse: \PhotoAsset.place)
    public var photos: [PhotoAsset] = []

    public init(
        id: UUID = UUID(),
        title: String,
        latitude: Double,
        longitude: Double,
        category: PlaceCategory,
        note: String? = nil,
        createdAt: Date = .now,
        period: GeologicalPeriod? = nil,
        formation: String? = nil,
        lithology: Lithology? = nil
    ) {
        self.id = id
        self.title = title
        self.latitude = latitude
        self.longitude = longitude
        self.category = category
        self.note = note
        self.createdAt = createdAt
        self.period = period
        self.formation = formation
        self.lithology = lithology
    }
}

public extension Place {
    var coordinate: CLLocationCoordinate2D {
        get { .init(latitude: latitude, longitude: longitude) }
        set {
            latitude = newValue.latitude
            longitude = newValue.longitude
        }
    }
}
