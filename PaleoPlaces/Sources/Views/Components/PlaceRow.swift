import SwiftUI
import SwiftData

struct PlaceRow: View {
    let place: Place

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: place.category.symbolName)
                .foregroundStyle(place.category.color)
            VStack(alignment: .leading) {
                Text(place.title)
                    .font(.headline)
                HStack(spacing: 8) {
                    if let period = place.period { Text(period.displayName).font(.caption).padding(4).background(.thinMaterial).clipShape(.capsule) }
                    if let lith = place.lithology { Text(lith.displayName).font(.caption).padding(4).background(.thinMaterial).clipShape(.capsule) }
                }
            }
            Spacer()
        }
    }
}
