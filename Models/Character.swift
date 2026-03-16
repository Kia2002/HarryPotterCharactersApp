//
//  Character.swift
//  HarryPotterApp
//
//  Created by Aleksa Vlaski on 13. 3. 2026..
//

import Foundation


struct Character: Identifiable, Codable, Hashable {
    
    
    let id: String
    let name: String
    let alternateNames: [String]
    let species: String
    let gender: String
    let house: String?
    let dateOfBirth: String?
    let yearOfBirth: Int?
    let wizard: Bool
    let ancestry: String
    let eyeColour: String
    let hairColour: String
    let wand: Wand
    let patronus: String
    let hogwartsStudent: Bool
    let hogwartsStaff: Bool
    let actor: String
    let alternateActors: [String]
    let alive: Bool
    let image: String?
    
    
    var hogwartsHouse: HogwartsHouse? {
        HogwartsHouse(rawValue: house ?? "")
    }
    
    var imageURL: URL? {
        guard let image, !image.isEmpty else { return nil }
        return URL(string: image)
    }
    
    var formattedDateOfBirth: String? {
        guard let dateOfBirth, !dateOfBirth.isEmpty else { return nil }
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "dd-MM-yyyy"
        guard let date = inputFormatter.date(from: dateOfBirth) else { return nil }
        let outputFormatter = DateFormatter()
        outputFormatter.dateStyle = .long
        outputFormatter.timeStyle = .none
        return outputFormatter.string(from: date)
    }
    
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case alternateNames     = "alternate_names"
        case species
        case gender
        case house
        case dateOfBirth
        case yearOfBirth
        case wizard
        case ancestry
        case eyeColour
        case hairColour
        case wand
        case patronus
        case hogwartsStudent
        case hogwartsStaff
        case actor
        case alternateActors    = "alternate_actors"
        case alive
        case image
    }
    
    
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        
        id               = try c.decode(String.self,   forKey: .id)
        name             = try c.decode(String.self,   forKey: .name)
        alternateNames   = (try? c.decode([String].self, forKey: .alternateNames)) ?? []
        species          = (try? c.decode(String.self, forKey: .species))          ?? ""
        gender           = (try? c.decode(String.self, forKey: .gender))           ?? ""
        house            = try? c.decode(String.self,  forKey: .house)
        dateOfBirth      = try? c.decode(String.self,  forKey: .dateOfBirth)
        yearOfBirth      = try? c.decode(Int.self,     forKey: .yearOfBirth)
        wizard           = (try? c.decode(Bool.self,   forKey: .wizard))           ?? false
        ancestry         = (try? c.decode(String.self, forKey: .ancestry))         ?? ""
        eyeColour        = (try? c.decode(String.self, forKey: .eyeColour))        ?? ""
        hairColour       = (try? c.decode(String.self, forKey: .hairColour))       ?? ""
        wand             = (try? c.decode(Wand.self,   forKey: .wand))             ?? Wand()
        patronus         = (try? c.decode(String.self, forKey: .patronus))         ?? ""
        hogwartsStudent  = (try? c.decode(Bool.self,   forKey: .hogwartsStudent))  ?? false
        hogwartsStaff    = (try? c.decode(Bool.self,   forKey: .hogwartsStaff))    ?? false
        actor            = (try? c.decode(String.self, forKey: .actor))            ?? ""
        alternateActors  = (try? c.decode([String].self, forKey: .alternateActors)) ?? []
        alive            = (try? c.decode(Bool.self,   forKey: .alive))            ?? true
        image            = try? c.decode(String.self,  forKey: .image)
    }
}


extension Character {
    struct Wand: Codable, Hashable {
        let wood: String
        let core: String
        let length: Double?
        
        init(wood: String = "", core: String = "", length: Double? = nil) {
            self.wood   = wood
            self.core   = core
            self.length = length
        }
        
        var isKnown: Bool {
            !wood.isEmpty || !core.isEmpty || length != nil
        }
        
        var description: String {
            var parts: [String] = []
            if !wood.isEmpty  { parts.append(wood.capitalized) }
            if !core.isEmpty  { parts.append(core) }
            if let length     { parts.append("\(length)″") }
            return parts.isEmpty ? "Unknown" : parts.joined(separator: ", ")
        }
    }
}


enum HogwartsHouse: String, CaseIterable, Identifiable {
    case gryffindor = "Gryffindor"
    case slytherin  = "Slytherin"
    case ravenclaw  = "Ravenclaw"
    case hufflepuff = "Hufflepuff"
    
    var id: String { rawValue }
    
    var color: String {
        switch self {
        case .gryffindor: return "#740001"
        case .slytherin:  return "#1A472A"
        case .ravenclaw:  return "#0E1A40"
        case .hufflepuff: return "#FFD800"
        }
    }
    
    var animal: String {
        switch self {
        case .gryffindor: return "🦁"
        case .slytherin:  return "🐍"
        case .ravenclaw:  return "🦅"
        case .hufflepuff: return "🦡"
        }
    }
}


#if DEBUG
extension Character {
    static let mock = Character.mockHarry
    
    static let mockHarry = makePreview(
        id: "1",
        name: "Harry Potter",
        house: "Gryffindor",
        patronus: "stag",
        actor: "Daniel Radcliffe",
        alive: true,
        image: "https://ik.imagekit.io/hpapi/harry.jpg"
    )
    
    static let mockHermione = makePreview(
        id: "2",
        name: "Hermione Granger",
        house: "Gryffindor",
        patronus: "otter",
        actor: "Emma Watson",
        alive: true,
        image: "https://ik.imagekit.io/hpapi/hermione.jpeg"
    )
    
    static let mockSnape = makePreview(
        id: "3",
        name: "Severus Snape",
        house: "Slytherin",
        patronus: "doe",
        actor: "Alan Rickman",
        alive: false,
        image: "https://ik.imagekit.io/hpapi/snape.jpg"
    )
    
    static let allMocks: [Character] = [mockHarry, mockHermione, mockSnape]
    
    private static func makePreview(
        id: String,
        name: String,
        house: String?,
        patronus: String,
        actor: String,
        alive: Bool,
        image: String?
    ) -> Character {
        let json = """
        {
            "id": "\(id)",
            "name": "\(name)",
            "alternate_names": [],
            "species": "human",
            "gender": "male",
            "house": \(house.map { "\"\($0)\"" } ?? "null"),
            "wizard": true,
            "ancestry": "half-blood",
            "eyeColour": "green",
            "hairColour": "black",
            "wand": { "wood": "holly", "core": "phoenix tail feather", "length": 11 },
            "patronus": "\(patronus)",
            "hogwartsStudent": true,
            "hogwartsStaff": false,
            "actor": "\(actor)",
            "alternate_actors": [],
            "alive": \(alive),
            "image": \(image.map { "\"\($0)\"" } ?? "null")
        }
        """.data(using: .utf8)!
        return try! JSONDecoder().decode(Character.self, from: json)
    }
}
#endif
