import SwiftUI
import SwiftData

struct PlacesListScreen: View {
    @EnvironmentObject private var filter: FilterState
    @EnvironmentObject private var appState: AppState
    @Environment(\.modelContext) private var context
    @Query(sort: \Place.visitedAt, order: .reverse) private var places: [Place]

    @State private var searchText: String = ""
    @State private var showAdd = false

    var body: some View {
        NavigationStack {
            Group {
                if places.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "mappin.and.ellipse")
                            .font(.system(size: 48))
                            .foregroundStyle(.secondary)
                        Text("No places yet")
                            .font(.headline)
                        Text("Add your first site from the Map or here.")
                            .font(.subheadline).foregroundStyle(.secondary)
                    }
                    .padding()
                } else {
                    List {
                        ForEach(filteredPlaces()) { place in
                            NavigationLink(value: place) {
                                HStack(alignment: .top, spacing: 12) {
                                    Circle().fill(place.category.color).frame(width: 12, height: 12)
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(place.title).font(.headline)
                                        Text(place.geologicalPeriod.rawValue).font(.subheadline).foregroundStyle(.secondary)
                                        Text(place.visitedAt, style: .date).font(.footnote).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                        .onDelete(perform: delete)
                    }
                }
            }
            .navigationTitle("Places")
            .searchable(text: $searchText)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button(action: { showAdd = true }) { Image(systemName: "plus") } }
            }
            .sheet(isPresented: $showAdd) { AddEditPlaceScreen() }
            .navigationDestination(for: Place.self) { place in PlaceDetailScreen(place: place) }
        }
    }

    private func filteredPlaces() -> [Place] {
        let base = places.filter { p in filter.contains(p.visitedAt) }
        guard !searchText.isEmpty else { return base }
        return base.filter { p in p.title.localizedCaseInsensitiveContains(searchText) || (p.notes ?? "").localizedCaseInsensitiveContains(searchText) }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets { context.delete(filteredPlaces()[index]) }
        try? context.save()
    }
}
