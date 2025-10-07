import Foundation
import SwiftUI

public enum PlaceCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case digSite
    case outcrop
    case researchSite
    case museum
    case lab
    case travel
    case work
    case other

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .digSite: return "Dig Site"
        case .outcrop: return "Outcrop"
        case .researchSite: return "Research Site"
        case .museum: return "Museum"
        case .lab: return "Lab"
        case .travel: return "Travel"
        case .work: return "Work"
        case .other: return "Other"
        }
    }

    public var symbolName: String {
        switch self {
        case .digSite: return "hammer"
        case .outcrop: return "mountain.2"
        case .researchSite: return "book"
        case .museum: return "building.columns"
        case .lab: return "testtube.2"
        case .travel: return "airplane"
        case .work: return "briefcase"
        case .other: return "mappin"
        }
    }

    public var color: Color {
        switch self {
        case .digSite: return .brown
        case .outcrop: return .orange
        case .researchSite: return .blue
        case .museum: return .purple
        case .lab: return .teal
        case .travel: return .pink
        case .work: return .gray
        case .other: return .green
        }
    }
}

public enum GeologicalPeriod: String, Codable, CaseIterable, Identifiable, Sendable {
    case precambrian
    case cambrian
    case ordovician
    case silurian
    case devonian
    case carboniferous
    case permian
    case triassic
    case jurassic
    case cretaceous
    case paleogene
    case neogene
    case quaternary

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .precambrian: return "Precambrian"
        case .cambrian: return "Cambrian"
        case .ordovician: return "Ordovician"
        case .silurian: return "Silurian"
        case .devonian: return "Devonian"
        case .carboniferous: return "Carboniferous"
        case .permian: return "Permian"
        case .triassic: return "Triassic"
        case .jurassic: return "Jurassic"
        case .cretaceous: return "Cretaceous"
        case .paleogene: return "Paleogene"
        case .neogene: return "Neogene"
        case .quaternary: return "Quaternary"
        }
    }
}

public enum Lithology: String, Codable, CaseIterable, Identifiable, Sendable {
    case sandstone
    case limestone
    case shale
    case conglomerate
    case siltstone
    case dolomite
    case chert
    case basalt
    case granite
    case gabbro
    case rhyolite
    case tuff
    case marl
    case mudstone
    case coal
    case chalk

    public var id: String { rawValue }

    public var displayName: String {
        rawValue.capitalized
    }
}