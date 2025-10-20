import SwiftUI
import MapKit
import CoreLocation
import SwiftData

struct MapScreen: View {
    @Environment(\.openURL) private var openURL
    @EnvironmentObject private var filter: FilterState
    @EnvironmentObject private var appState: AppState
    @Environment(\.modelContext) private var context
    @Query(sort: \Place.visitedAt, order: .reverse) private var places: [Place]

    @State private var position: MapCameraPosition = .userLocation(fallback: .automatic)
    @State private var mapStyle: MapStyle = .standard
    @State private var stagedCoordinate: CLLocationCoordinate2D? = nil
    @State private var showAddSheet = false
    @State private var selectedPlace: Place? = nil

    var body: some View {
        NavigationStack {
            MapReader { proxy in
                ZStack(alignment: .bottomTrailing) {
                    Map(position: $position) {
                        ForEach(places) { place in
                            let isInFilter = filter.contains(place.visitedAt) && filter.activeInterval != nil
                            let color: Color = isInFilter ? .red : place.category.color.opacity(filter.activeInterval == nil ? 1 : 0.6)
                            Annotation(place.title, coordinate: CLLocationCoordinate2D(latitude: place.latitude, longitude: place.longitude)) {
                                ZStack {
                                    Circle().fill(color).frame(width: 14, height: 14).shadow(radius: 2)
                                    Circle().stroke(.white, lineWidth: 2).frame(width: 14, height: 14)
                                }
                                .onTapGesture { selectedPlace = place }
                            }
                        }
                        UserAnnotation()
                    }
                    .mapStyle(mapStyle)
                    .ignoresSafeArea(edges: [.bottom])
                    .gesture(LongPressGesture(minimumDuration: 0.5).sequenced(before: DragGesture(minimumDistance: 0)).onEnded { value in
                        switch value {
                        case .second(true, let drag):
                            if let loc = drag?.location, let coord = proxy.convert(loc, from: .local) {
                                stagedCoordinate = coord
                            }
                        default: break
                        }
                    })

                    VStack(spacing: 12) {
                        Button { recenter() } label: {
                            Image(systemName: "location.fill")
                                .font(.title3)
                                .padding(12)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
                        }
                        Button { toggleMapStyle() } label: {
                            Image(systemName: mapStyle == .standard ? "globe.americas.fill" : "map")
                                .font(.title3)
                                .padding(12)
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
                        }
                        if let _ = stagedCoordinate {
                            Button {
                                showAddSheet = true
                            } label: {
                                Label("Add Here", systemImage: "plus")
                                    .font(.headline)
                                    .padding(.horizontal, 16).padding(.vertical, 10)
                                    .background(Color.accentColor, in: Capsule())
                                    .foregroundStyle(.white)
                                    .shadow(radius: 3)
                            }
                            .transition(.move(edge: .trailing))
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Field Map")
            .sheet(item: $selectedPlace) { place in
                PlaceDetailScreen(place: place)
            }
            .sheet(isPresented: $showAddSheet, onDismiss: { stagedCoordinate = nil }) {
                AddEditPlaceScreen(stagedCoordinate: stagedCoordinate)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if filter.activeInterval != nil {
                        Text(rangeLabel())
                            .font(.footnote)
                            .padding(6)
                            .background(.thinMaterial, in: Capsule())
                    }
                }
            }
            .onChange(of: appState.mapCenter) { _, newCenter in
                if let c = newCenter {
                    position = .region(MKCoordinateRegion(center: c, span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)))
                    appState.mapCenter = nil
                    appState.selectedTab = .map
                }
            }
            .onAppear {
                LocationManager.shared.requestWhenInUse()
                if let c = appState.mapCenter {
                    position = .region(MKCoordinateRegion(center: c, span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)))
                    appState.mapCenter = nil
                }
            }
        }
    }

    private func recenter() {
        position = .userLocation(fallback: .automatic)
    }

    private func toggleMapStyle() { mapStyle = (mapStyle == .standard ? .imagery : .standard) }

    private func rangeLabel() -> String {
        guard let interval = filter.activeInterval else { return "" }
        let df = DateFormatter()
        df.dateStyle = .short
        return "\(df.string(from: interval.start)) – \(df.string(from: interval.end))"
    }
}
