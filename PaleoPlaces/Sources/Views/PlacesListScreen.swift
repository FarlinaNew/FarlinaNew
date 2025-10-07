import SwiftUI
import SwiftData

struct PlacesListScreen: View {
    @Environment(\.modelContext) private var context
    @Query(sort: [SortDescriptor(\.createdAt, order: .reverse)]) private var places: [Place]

    var body: some View {
        NavigationStack {
            Group {
                if places.isEmpty {
                    ContentUnavailableView("No places yet", systemImage: "mappin.slash", description: Text("Add a place from the map."))
                } else {
                    List(places) { place in
                        NavigationLink(value: place) {
                            PlaceRow(place: place)
                        }
                    }
                }
            }
            .navigationTitle("Places")
            .navigationDestination(for: Place.self) { place in
                PlaceDetailScreen(place: place)
            }
        }
    }
}

#Preview {
    PlacesListScreen()
}
