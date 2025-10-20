import SwiftUI
import SwiftData

struct SettingsScreen: View {
    @EnvironmentObject private var filter: FilterState
    @Query(sort: \Place.visitedAt, order: .reverse) private var places: [Place]

    @State private var csvURL: URL? = nil
    @State private var pdfURL: URL? = nil

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("About")) {
                    HStack { Text("App"); Spacer(); Text("PaleoPlaces") }
                    HStack { Text("Version"); Spacer(); Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0") }
                }
                Section(header: Text("Export"), footer: Text("Exports respect the current time filter set in Stats.")) {
                    if let csvURL { ShareLink("Share CSV", item: csvURL) }
                    if let pdfURL { ShareLink("Share PDF", item: pdfURL) }
                    Button("Prepare CSV") { Task { try? await prepareCSV() } }
                    Button("Prepare PDF") { Task { try? await preparePDF() } }
                }
            }
            .navigationTitle("Settings")
        }
    }

    private func filteredPlaces() -> [Place] { places.filter { filter.contains($0.visitedAt) } }

    private func prepareCSV() async throws {
        let url = try ExportService.exportCSV(places: filteredPlaces())
        await MainActor.run { self.csvURL = url }
    }

    private func preparePDF() async throws {
        let filtered = filteredPlaces()
        let title: String
        if let interval = filter.activeInterval {
            let df = DateFormatter(); df.dateStyle = .medium
            title = "PaleoPlaces Summary \(df.string(from: interval.start)) – \(df.string(from: interval.end))"
        } else { title = "PaleoPlaces Summary All Time" }
        let url = try await ExportService.exportPDF(title: title, places: filtered)
        await MainActor.run { self.pdfURL = url }
    }
}
