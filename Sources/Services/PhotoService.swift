import SwiftUI
import Photos
import PhotosUI
import UIKit

enum PhotoServiceError: Error { case imageLoadFailed, saveFailed }

struct PhotoService {
    static func savePickerItemsToLibraryAndReturnIds(_ items: [PhotosPickerItem]) async throws -> [String] {
        var identifiers: [String] = []
        for item in items {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                let id = try await saveImageToPhotoLibrary(image)
                identifiers.append(id)
            } else if let uiImage = try? await item.loadTransferable(type: UIImage.self) {
                let id = try await saveImageToPhotoLibrary(uiImage)
                identifiers.append(id)
            } else {
                throw PhotoServiceError.imageLoadFailed
            }
        }
        return identifiers
    }

    static func saveImageToPhotoLibrary(_ image: UIImage) async throws -> String {
        return try await withCheckedThrowingContinuation { continuation in
            var localId: String?
            PHPhotoLibrary.shared().performChanges({
                let request = PHAssetChangeRequest.creationRequestForAsset(from: image)
                localId = request.placeholderForCreatedAsset?.localIdentifier
            }, completionHandler: { success, error in
                if let error = error { continuation.resume(throwing: error); return }
                guard success, let id = localId else { continuation.resume(throwing: PhotoServiceError.saveFailed); return }
                continuation.resume(returning: id)
            })
        }
    }
}
