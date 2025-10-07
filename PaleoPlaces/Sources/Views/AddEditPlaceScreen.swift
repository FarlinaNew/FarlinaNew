import SwiftUI
import SwiftData
import CoreLocation

struct AddEditPlaceScreen: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var title: String
    @State private var note: String
    @State private var category: PlaceCategory
    @State private var period: GeologicalPeriod?
    @State private var formation: String
    @State private var lithology: Lithology?

    let initialCoordinate: CLLocationCoordinate2D
    let existingPlace: Place?

    init(coordinate: CLLocationCoordinate2D, editing place: Place? = nil) {
        self.initialCoordinate = coordinate
        self.existingPlace = place
        _title = State(initialValue: place?.title ?? "")
        _note = State(initialValue: place?.note ?? "")
        _category = State(initialValue: place?.category ?? .other)
        _period = State(initialValue: place?.period)
        _formation = State(initialValue: place?.formation ?? "")
        _lithology = State(initialValue: place?.lithology)
    }

    var body: some View {
        Form {
            Section("Overview") {
                TextField("Title", text: $title)
                Picker("Category", selection: $category) {
                    ForEach(PlaceCategory.allCases) { cat in
                        Label(cat.displayName, systemImage: cat.symbolName).tag(cat)
                    }
                }
                TextField("Note", text: $note, axis: .vertical)
            }
            Section("Geology") {
                Picker("Period", selection: Binding($period, default: .jurassic)) {
                    Text("None").tag(Optional<GeologicalPeriod>.none)
                    ForEach(GeologicalPeriod.allCases) { p in
                        Text(p.displayName).tag(Optional(p))
                    }
                }
                TextField("Formation", text: $formation)
                Picker("Lithology", selection: Binding($lithology, default: .sandstone)) {
                    Text("None").tag(Optional<Lithology>.none)
                    ForEach(Lithology.allCases) { l in
                        Text(l.displayName).tag(Optional(l))
                    }
                }
            }
        }
        .navigationTitle(existingPlace == nil ? "Add Place" : "Edit Place")
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Save") { save() }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }

    private func save() {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if let existingPlace {
            existingPlace.title = trimmedTitle
            existingPlace.note = note.isEmpty ? nil : note
            existingPlace.category = category
            existingPlace.period = period
            existingPlace.formation = formation.isEmpty ? nil : formation
            existingPlace.lithology = lithology
        } else {
            let place = Place(
                title: trimmedTitle,
                latitude: initialCoordinate.latitude,
                longitude: initialCoordinate.longitude,
                category: category,
                note: note.isEmpty ? nil : note,
                period: period,
                formation: formation.isEmpty ? nil : formation,
                lithology: lithology
            )
            context.insert(place)
        }
        try? context.save()
        dismiss()
    }
}

private extension Binding where Value == GeologicalPeriod? {
    init(_ source: Binding<GeologicalPeriod?>, default defaultValue: GeologicalPeriod) {
        self.init(get: { source.wrappedValue ?? defaultValue }, set: { source.wrappedValue = $0 })
    }
}

private extension Binding where Value == Lithology? {
    init(_ source: Binding<Lithology?>, default defaultValue: Lithology) {
        self.init(get: { source.wrappedValue ?? defaultValue }, set: { source.wrappedValue = $0 })
    }
}
