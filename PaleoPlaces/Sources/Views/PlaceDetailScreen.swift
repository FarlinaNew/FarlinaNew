import SwiftUI
import SwiftData
import MapKit

struct PlaceDetailScreen: View {
    @Environment(\..dismiss) private var dismiss
    @Environment(\..modelContext) private var context

    @Bindable var place: Place

    var body: some View {
        Form {
            Section("Overview") {
                TextField("Title", text: $place.title)
                Picker("Category", selection: $place.category) {
                    ForEach(PlaceCategory.allCases) { cat in
                        Label(cat.displayName, systemImage: cat.symbolName).tag(cat)
                    }
                }
                TextField("Note", text: Binding($place.note, default: ""))
            }

            Section("Geology") {
                Picker("Period", selection: Binding($place.period, default: .jurassic)) {
                    Text("None").tag(Optional<GeologicalPeriod>.none)
                    ForEach(GeologicalPeriod.allCases) { p in
                        Text(p.displayName).tag(Optional(p))
                    }
                }
                TextField("Formation", text: Binding($place.formation, default: ""))
                Picker("Lithology", selection: Binding($place.lithology, default: .sandstone)) {
                    Text("None").tag(Optional<Lithology>.none)
                    ForEach(Lithology.allCases) { l in
                        Text(l.displayName).tag(Optional(l))
                    }
                }
            }

            Section("Location") {
                Map(initialPosition: .region(.init(center: place.coordinate, span: .init(latitudeDelta: 0.02, longitudeDelta: 0.02))))
                    .frame(height: 160)
                LabeledContent("Latitude") { Text(String(format: "%.5f", place.latitude)) }
                LabeledContent("Longitude") { Text(String(format: "%.5f", place.longitude)) }
            }
        }
        .navigationTitle(place.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(role: .destructive) {
                    context.delete(place)
                    try? context.save()
                    dismiss()
                } label: { Image(systemName: "trash") }
            }
        }
    }
}

private extension Binding where Value == String? {
    init(_ source: Binding<String?>, default defaultValue: String) {
        self.init(get: { source.wrappedValue ?? defaultValue }, set: { source.wrappedValue = $0 })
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
