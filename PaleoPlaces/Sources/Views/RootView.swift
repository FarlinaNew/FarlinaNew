import SwiftUI
import MapKit

struct RootView: View {
    @State private var selectedTab: Int = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack { MapScreen() }
                .tabItem { Label("Map", systemImage: "map") }
                .tag(0)
            NavigationStack { PlacesListScreen() }
                .tabItem { Label("Places", systemImage: "list.bullet") }
                .tag(1)
            NavigationStack { SettingsScreen() }
                .tabItem { Label("Settings", systemImage: "gear") }
                .tag(2)
        }
    }
}

#Preview {
    RootView()
}
