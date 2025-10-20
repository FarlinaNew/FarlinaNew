import SwiftUI
import SwiftData

@main
struct PaleoPlacesApp: App {
    @StateObject private var filterState = FilterState()
    @StateObject private var appState = AppState()
    private let container: ModelContainer

    init() {
        let schema = Schema([
            Place.self,
            PhotoAsset.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            container = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(filterState)
                .environmentObject(appState)
                .onAppear {
                    // Seed shortly after launch
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        SeedData.seedIfNeeded(container: container)
                    }
                }
        }
        .modelContainer(container)
    }
}

struct RootView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        TabView(selection: $appState.selectedTab) {
            MapScreen()
                .tabItem { Label("Map", systemImage: "map") }
                .tag(AppTab.map)

            PlacesListScreen()
                .tabItem { Label("Places", systemImage: "list.bullet") }
                .tag(AppTab.places)

            StatsScreen()
                .tabItem { Label("Stats", systemImage: "chart.bar.fill") }
                .tag(AppTab.stats)

            SettingsScreen()
                .tabItem { Label("Settings", systemImage: "gear") }
                .tag(AppTab.settings)
        }
        .tint(.accentColor)
    }
}
