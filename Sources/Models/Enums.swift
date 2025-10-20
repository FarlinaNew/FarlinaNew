import Foundation
import SwiftUI

enum PlaceCategory: String, CaseIterable, Codable, Identifiable {
    case fossil_site, outcrop, museum, lab, misc
    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .fossil_site: return "Fossil Site"
        case .outcrop: return "Outcrop"
        case .museum: return "Museum"
        case .lab: return "Lab"
        case .misc: return "Misc"
        }
    }

    var color: Color {
        switch self {
        case .fossil_site: return .orange
        case .outcrop: return .brown
        case .museum: return .blue
        case .lab: return .green
        case .misc: return .gray
        }
    }
}

enum GeologicalPeriod: String, CaseIterable, Codable, Identifiable {
    case Precambrian, Cambrian, Ordovician, Silurian, Devonian,
         Carboniferous, Permian, Triassic, Jurassic, Cretaceous, Paleogene, Neogene, Quaternary
    var id: String { rawValue }
}
