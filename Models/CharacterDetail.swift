import Foundation
import SwiftUI

struct CharacterDetail: Identifiable {

    struct WandInfo {
        let wood: String
        let core: String
        let length: Double?

        var isKnown: Bool { !wood.isEmpty || !core.isEmpty }

        var description: String {
            var parts: [String] = []
            if !wood.isEmpty { parts.append(wood.capitalized) }
            if !core.isEmpty { parts.append(core) }
            if let length    { parts.append("\(length)″") }
            return parts.isEmpty ? "Unknown" : parts.joined(separator: ", ")
        }
    }

    let id: String
    let name: String
    let imageURL: URL?
    let status: LifeStatus
    let species: String
    let gender: Gender
    let house: String?
    let dateOfBirth: String?
    let patronus: String?
    let actor: String?
    let ancestry: String?
    let wand: WandInfo?
}

enum Gender {
    case male
    case female
    case unknown

    var label: String {
        switch self {
        case .male:    return "Male"
        case .female:  return "Female"
        case .unknown: return "Unknown"
        }
    }
}
enum LifeStatus {
    case alive, dead, unknown

    var label: String {
        switch self {
        case .alive:   return "Alive"
        case .dead:    return "Dead"
        case .unknown: return "Unknown"
        }
    }

    var systemImage: String {
        switch self {
        case .alive:   return "heart.fill"
        case .dead:    return "cross.fill"
        case .unknown: return "questionmark.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .alive:   return .green
        case .dead:    return .red
        case .unknown: return .gray
        }
    }
}
