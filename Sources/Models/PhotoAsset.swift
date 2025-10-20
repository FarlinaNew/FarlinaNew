import Foundation
import SwiftData

@Model
final class PhotoAsset {
    @Attribute(.unique) var id: UUID
    var localIdentifier: String?
    var caption: String?

    init(id: UUID = UUID(), localIdentifier: String? = nil, caption: String? = nil) {
        self.id = id
        self.localIdentifier = localIdentifier
        self.caption = caption
    }
}
