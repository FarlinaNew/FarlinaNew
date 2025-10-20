import SwiftUI
import SwiftData
import Charts

struct StatsScreen: View {
    @EnvironmentObject private var filter: FilterState
    @Query(sort: \Place.visitedAt, order: .reverse) private var places: [Place]

    @State private var exportingCSV = false
    @State private var exportingPDF = false
    @State private var csvURL: URL? = nil
    @State private var pdfURL: URL? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    filterBar

                    let filtered = filteredPlaces()
                    statsSummary(filtered: filtered)
                    categoryChart(filtered: filtered)
                    periodBreakdown(filtered: filtered)
                    placesGrid(filtered: filtered)

                    HStack(spacing: 12) {
                        if let url = csvURL { ShareLink("Share CSV", item: url) }
                        if let url = pdfURL { ShareLink("Share PDF", item: url) }
                    }
                }
                .padding()
            }
            .navigationTitle("Statistics")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu("Export") {
                        Button("Export CSV") { Task { try? await exportCSV() } }
                        Button("Export PDF") { Task { try? await exportPDF() } }
                    }
                }
            }
        }
    }

    private var filterBar: some View {
        VStack(alignment: .leading, spacing: 10) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(QuickRange.allTime == .allTime ? [QuickRange.thisYear, .lastYear, .last30Days, .allTime, .custom] : QuickRange.allCases, id: \.self) { r in
                        Button(action: { filter.selectedRange = r }) {
                            Text(r.rawValue)
                                .font(.subheadline)
                                .padding(.horizontal, 12).padding(.vertical, 8)
                                .background(filter.selectedRange == r ? Color.accentColor : Color.secondary.opacity(0.15), in: Capsule())
                                .foregroundStyle(filter.selectedRange == r ? .white : .primary)
                        }
                    }
                }
            }
            if filter.selectedRange == .custom {
                HStack {
                    DatePicker("Start", selection: $filter.customStart, displayedComponents: .date)
                    DatePicker("End", selection: $filter.customEnd, displayedComponents: .date)
                }
            }
        }
    }

    private func statsSummary(filtered: [Place]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Places in range: \(filtered.count)").font(.title3).bold()
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    private func categoryChart(filtered: [Place]) -> some View {
        let counts = Dictionary(grouping: filtered, by: { $0.category }).mapValues { $0.count }
        return VStack(alignment: .leading, spacing: 8) {
            Text("By Category").font(.headline)
            Chart {
                ForEach(PlaceCategory.allCases, id: \.self) { c in
                    BarMark(
                        x: .value("Count", counts[c] ?? 0),
                        y: .value("Category", c.displayName)
                    )
                    .foregroundStyle(c.color)
                }
            }
            .frame(height: 200)
        }
    }

    private func periodBreakdown(filtered: [Place]) -> some View {
        let counts = Dictionary(grouping: filtered, by: { $0.geologicalPeriod }).mapValues { $0.count }
        return VStack(alignment: .leading, spacing: 8) {
            Text("By Period").font(.headline)
            ForEach(GeologicalPeriod.allCases, id: \.self) { p in
                HStack {
                    Text(p.rawValue)
                    Spacer()
                    Text("\(counts[p] ?? 0)").bold()
                }
                .padding(.vertical, 4)
            }
        }
        .padding()
        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    private func placesGrid(filtered: [Place]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Places").font(.headline)
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(filtered) { p in
                    VStack(alignment: .leading, spacing: 6) {
                        HStack { Circle().fill(p.category.color).frame(width: 10, height: 10); Text(p.title).lineLimit(1).font(.headline) }
                        Text(p.geologicalPeriod.rawValue).font(.footnote).foregroundStyle(.secondary)
                        Text(p.visitedAt, style: .date).font(.footnote).foregroundStyle(.secondary)
                    }
                    .padding()
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
                }
            }
        }
    }

    private func filteredPlaces() -> [Place] {
        places.filter { filter.contains($0.visitedAt) }
    }

    private func exportCSV() async throws {
        let filtered = filteredPlaces()
        let url = try ExportService.exportCSV(places: filtered)
        await MainActor.run { self.csvURL = url }
    }

    private func exportPDF() async throws {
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
