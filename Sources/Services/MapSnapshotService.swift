import Foundation
import MapKit
import UIKit

struct MapSnapshotService {
    static func snapshot(places: [Place], size: CGSize = CGSize(width: 800, height: 600)) async throws -> UIImage {
        let options = MKMapSnapshotter.Options()
        options.size = size
        options.showsBuildings = true
        options.traitCollection = UITraitCollection(userInterfaceStyle: .unspecified)

        if let region = regionFitting(places: places) {
            options.region = region
        } else {
            options.region = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 20, longitude: 0), span: MKCoordinateSpan(latitudeDelta: 120, longitudeDelta: 240))
        }

        let snapshotter = MKMapSnapshotter(options: options)
        let snapshot: MKMapSnapshotter.Snapshot = try await withCheckedThrowingContinuation { continuation in
            snapshotter.start { snapshot, error in
                if let error { continuation.resume(throwing: error) }
                else if let snapshot { continuation.resume(returning: snapshot) }
                else { continuation.resume(throwing: NSError(domain: "MapSnapshotService", code: -1)) }
            }
        }
        let image = snapshot.image

        UIGraphicsBeginImageContextWithOptions(size, true, 0)
        image.draw(at: .zero)

        for place in places {
            let coord = CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)
            let point = snapshot.point(for: coord)

            let markerSize: CGFloat = 10
            let markerRect = CGRect(x: point.x - markerSize/2, y: point.y - markerSize/2, width: markerSize, height: markerSize)

            let path = UIBezierPath(ovalIn: markerRect)
            UIColor.red.setFill()
            path.fill()
        }

        let composed = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return composed ?? image
    }

    private static func regionFitting(places: [Place]) -> MKCoordinateRegion? {
        guard !places.isEmpty else { return nil }
        var minLat = 90.0, maxLat = -90.0, minLon = 180.0, maxLon = -180.0
        for p in places {
            minLat = min(minLat, p.latitude)
            maxLat = max(maxLat, p.latitude)
            minLon = min(minLon, p.longitude)
            maxLon = max(maxLon, p.longitude)
        }
        let center = CLLocationCoordinate2D(latitude: (minLat + maxLat)/2, longitude: (minLon + maxLon)/2)
        let span = MKCoordinateSpan(latitudeDelta: max(0.05, (maxLat - minLat) * 1.5), longitudeDelta: max(0.05, (maxLon - minLon) * 1.5))
        return MKCoordinateRegion(center: center, span: span)
    }
}
