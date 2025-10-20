import SwiftUI
import PhotosUI
import SwiftData
import CoreLocation

struct AddEditPlaceScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    var place: Place?
    var stagedCoordinate: CLLocationCoordinate2D?

    @State private var title: String = ""
    @State private var notes: String = ""
    @State private var latitude: Double = 0
    @State private var longitude: Double = 0
    @State private var visitedAt: Date = Date()
    @State private var category: PlaceCategory = .fossil_site
    @State private var period: GeologicalPeriod = .Quaternary
    @State private var photoItems: [PhotosPickerItem] = []

    @State private var showAlert = false

    init(place: Place? = nil, stagedCoordinate: CLLocationCoordinate2D? = nil) {
        self.place = place
        self.stagedCoordinate = stagedCoordinate
    }

    var body: some View {
        NavigationStack {
            Form {
                Section(header: Text("Details")) {
                    TextField("Title", text: $title)
                    DatePicker("Visited", selection: $visitedAt, displayedComponents: .date)
                    Picker("Category", selection: $category) {
                        ForEach(PlaceCategory.allCases) { c in Text(c.displayName).tag(c) }
                    }
                    Picker("Period", selection: $period) {
                        ForEach(GeologicalPeriod.allCases) { p in Text(p.rawValue).tag(p) }
                    }
                }
                Section(header: Text("Location")) {
                    HStack { Text("Latitude"); Spacer(); Text("\(latitude, specifier: "%.6f")") }
                    HStack { Text("Longitude"); Spacer(); Text("\(longitude, specifier: "%.6f")") }
                }
                Section(header: Text("Notes")) {
                    TextEditor(text: $notes).frame(minHeight: 120)
                }
                Section(header: Text("Photos")) {
                    PhotosPicker(selection: $photoItems, maxSelectionCount: 6, matching: .images) {
                        Label("Select Photos", systemImage: "photo.on.rectangle")
                    }
                }
            }
            .navigationTitle(place == nil ? "Add Place" : "Edit Place")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) { Button("Save") { Task { await save() } } .bold() }
            }
            .alert("Title is required", isPresented: $showAlert) { Button("OK", role: .cancel) {} }
            .onAppear(perform: load)
        }
    }

    private func load() {
        if let place {
            title = place.title
            notes = place.notes ?? ""
            latitude = place.latitude
            longitude = place.longitude
            visitedAt = place.visitedAt
            category = place.category
            period = place.geologicalPeriod
        } else if let coord = stagedCoordinate {
            latitude = coord.latitude
            longitude = coord.longitude
        }
    }

    private func save() async {
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { showAlert = true; return }

        var photoAssets: [PhotoAsset] = []
        if !photoItems.isEmpty {
            if let ids = try? await PhotoService.savePickerItemsToLibraryAndReturnIds(photoItems) {
                photoAssets = ids.map { PhotoAsset(localIdentifier: $0) }
            }
        }

        if let place {
            place.title = title
            place.notes = notes.isEmpty ? nil : notes
            place.latitude = latitude
            place.longitude = longitude
            place.visitedAt = visitedAt
            place.category = category
            place.geologicalPeriod = period
            if !photoAssets.isEmpty { place.photos.append(contentsOf: photoAssets) }
        } else {
            let new = Place(title: title, notes: notes.isEmpty ? nil : notes, latitude: latitude, longitude: longitude, visitedAt: visitedAt, category: category, geologicalPeriod: period, photos: photoAssets)
            context.insert(new)
        }

        try? context.save()
        dismiss()
    }
}
