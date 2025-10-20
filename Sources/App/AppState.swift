import Foundation
import CoreLocation
import SwiftUI

enum AppTab: Hashable, CaseIterable { case map, places, stats, settings }

final class AppState: ObservableObject {
    @Published var selectedTab: AppTab = .map
    @Published var mapCenter: CLLocationCoordinate2D? = nil
    @Published var focusPlaceID: UUID? = nil
}
