import SwiftUI
import MapKit
import SwiftData

@main
struct PaleoPlacesApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
                .modelContainer(ModelContainerFactory.make())
        }
    }
}
