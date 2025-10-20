import SwiftUI
import MapKit
import SwiftData
import CoreLocation

struct PlaceDetailScreen: View, Identifiable {
    let id = UUID()
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var appState: AppState
    @Environment(\.modelContext) private var context

    @State var place: Place
    @State private var showEdit = false
    @State private var showDeleteAlert = false

    init(place: Place) {
        _place = State(initialValue: place)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack { Text(place.title).font(.largeTitle).bold(); Spacer() }
                    HStack(spacing: 12) {
                        Label(place.category.displayName, systemImage: "tag.fill").foregroundStyle(place.category.color)
                        Label(place.geologicalPeriod.rawValue, systemImage: "clock")
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                            Text(place.visitedAt, style: .date)
                        }
                    }
                    .font(.subheadline).foregroundStyle(.secondary)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Location").font(.headline)
                        Text("Lat: \(place.latitude, specifier: "%.6f")  Lon: \(place.longitude, specifier: "%.6f")")
                        Button { openOnMap() } label: { Label("Open on Map", systemImage: "map") }
                    }

                    if let notes = place.notes, !notes.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Notes").font(.headline)
                            Text(notes)
                        }
                    } else {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Notes").font(.headline)
                            Text("No notes provided.").foregroundStyle(.secondary)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Place Detail")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) { Button("Edit") { showEdit = true } }
                ToolbarItem(placement: .topBarTrailing) { Button(role: .destructive) { showDeleteAlert = true } label: { Image(systemName: "trash") } }
            }
            .sheet(isPresented: $showEdit) {
                AddEditPlaceScreen(place: place)
            }
            .alert("Delete this place?", isPresented: $showDeleteAlert) {
                Button("Delete", role: .destructive) { deletePlace() }
                Button("Cancel", role: .cancel) {}
            } message: { Text("This action cannot be undone.") }
        }
    }

    private func openOnMap() {
        appState.mapCenter = CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)
        appState.selectedTab = .map
        dismiss()
    }

    private func deletePlace() {
        context.delete(place)
        try? context.save()
        dismiss()
    }
}
