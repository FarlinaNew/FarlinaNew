import SwiftUI
import MapKit
import SwiftData

struct MapScreen: View {
    @State private var mapPosition: MapCameraPosition = .userLocation
    @StateObject private var locationManager = LocationManager.shared
    @Environment(\.modelContext) private var context
    @State private var isPresentingAdd: Bool = false
    @State private var pendingAddCoordinate: CLLocationCoordinate2D?

    var body: some View {
        Map(position: $mapPosition) {
            UserAnnotation()
            // TODO: show Place annotations later
        }
        .mapControls {
            MapCompass()
            MapPitchToggle()
            MapUserLocationButton()
        }
        .onAppear {
            locationManager.requestWhenInUse()
        }
        .overlay(alignment: .bottomTrailing) {
            Button {
                if let loc = locationManager.lastLocation?.coordinate ?? CLLocationManager().location?.coordinate {
                    pendingAddCoordinate = loc
                    isPresentingAdd = true
                }
            } label: {
                Label("Add Here", systemImage: "plus")
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(.thinMaterial)
                    .clipShape(Capsule())
                    .padding()
            }
        }
        .sheet(isPresented: $isPresentingAdd) {
            if let coord = pendingAddCoordinate {
                NavigationStack { AddEditPlaceScreen(coordinate: coord) }
            }
        }
    }
}

#Preview {
    MapScreen()
}
