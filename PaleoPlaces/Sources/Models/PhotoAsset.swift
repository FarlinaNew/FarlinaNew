import Foundation
import SwiftData

@Model
public final class PhotoAsset {
    public var id: UUID
    public var fileName: String
    public var createdAt: Date
    public var caption: String?

    @Relationship(inverse: \Place.photos)
    public var place: Place?

    public init(
        id: UUID = UUID(),
        fileName: String,
        createdAt: Date = .now,
        caption: String? = nil,
        place: Place? = nil
    ) {
        self.id = id
        self.fileName = fileName
        self.createdAt = createdAt
        self.caption = caption
        self.place = place
    }
}
