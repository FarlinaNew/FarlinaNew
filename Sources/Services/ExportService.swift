import Foundation
import UIKit

struct ExportService {
    static func exportCSV(places: [Place]) throws -> URL {
        let header = ["title","latitude","longitude","visitedAt","category","geologicalPeriod","notesLength"]
        var rows: [String] = []
        rows.append(header.joined(separator: ","))
        let iso = ISO8601DateFormatter()
        for p in places {
            let fields: [String] = [
                escape(p.title),
                String(p.latitude),
                String(p.longitude),
                iso.string(from: p.visitedAt),
                p.category.rawValue,
                p.geologicalPeriod.rawValue,
                String(p.notes?.count ?? 0)
            ]
            rows.append(fields.joined(separator: ","))
        }
        let csv = rows.joined(separator: "\n")
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("PaleoPlaces_Export_\(Int(Date().timeIntervalSince1970)).csv")
        try csv.data(using: .utf8)!.write(to: url)
        return url
    }

    static func exportPDF(title: String, places: [Place]) async throws -> URL {
        // Precompute snapshot since PDF renderer is synchronous
        let snapshotImage = try? await MapSnapshotService.snapshot(places: places, size: CGSize(width: 520, height: 380))

        // Build a PDF with: cover, map snapshot, table pages
        let pageRect = CGRect(x: 0, y: 0, width: 612, height: 792) // US Letter @72dpi
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("PaleoPlaces_Summary_\(Int(Date().timeIntervalSince1970)).pdf")

        let data = try renderer.pdfData { ctx in
            // Cover
            ctx.beginPage()
            let titleAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 28, weight: .bold)
            ]
            let smallAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 16, weight: .regular)
            ]
            (title as NSString).draw(at: CGPoint(x: 40, y: 80), withAttributes: titleAttrs)
            ("Total Places: \(places.count)" as NSString).draw(at: CGPoint(x: 40, y: 120), withAttributes: smallAttrs)

            // Map snapshot page
            ctx.beginPage()
            if let image = snapshotImage {
                image.draw(in: CGRect(x: 46, y: 80, width: 520, height: 380))
            }
            ("Map of filtered places" as NSString).draw(at: CGPoint(x: 40, y: 480), withAttributes: smallAttrs)

            // Table pages
            var y: CGFloat = 80
            let left: CGFloat = 40
            let col2: CGFloat = 220
            let col3: CGFloat = 380

            func drawHeader() {
                let headerAttrs: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 14, weight: .semibold)]
                ("Title" as NSString).draw(at: CGPoint(x: left, y: y), withAttributes: headerAttrs)
                ("Date" as NSString).draw(at: CGPoint(x: col2, y: y), withAttributes: headerAttrs)
                ("Category" as NSString).draw(at: CGPoint(x: col3, y: y), withAttributes: headerAttrs)
                y += 22
            }

            ctx.beginPage()
            drawHeader()
            let df = DateFormatter()
            df.dateStyle = .medium

            for p in places.sorted(by: { $0.visitedAt > $1.visitedAt }) {
                if y > pageRect.height - 80 { ctx.beginPage(); y = 80; drawHeader() }
                (p.title as NSString).draw(at: CGPoint(x: left, y: y), withAttributes: smallAttrs)
                (df.string(from: p.visitedAt) as NSString).draw(at: CGPoint(x: col2, y: y), withAttributes: smallAttrs)
                (p.category.displayName as NSString).draw(at: CGPoint(x: col3, y: y), withAttributes: smallAttrs)
                y += 20
            }
        }
        try data.write(to: url)
        return url
    }

    private static func escape(_ s: String) -> String {
        if s.contains(",") || s.contains("\"") || s.contains("\n") {
            let escaped = s.replacingOccurrences(of: "\"", with: "\"\"")
            return "\"\(escaped)\""
        }
        return s
    }
}
