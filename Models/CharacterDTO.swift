//
//  CharacterDTO.swift
//  HarryPotterApp
//
//  Created by Aleksa Vlaski on 13. 3. 2026..
//

import Foundation



struct CharacterDTO: Decodable {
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
    let wand: WandDTO
    let patronus: String
    let hogwartsStudent: Bool
    let hogwartsStaff: Bool
    let actor: String
    let alternateActors: [String]
    let alive: Bool
    let image: String?

    enum CodingKeys: String, CodingKey {
        case id, name, species, gender, house
        case dateOfBirth, yearOfBirth, wizard, ancestry
        case eyeColour, hairColour, wand, patronus
        case hogwartsStudent, hogwartsStaff, actor, alive, image
        case alternateNames  = "alternate_names"
        case alternateActors = "alternate_actors"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id              = try  c.decode(String.self,    forKey: .id)
        name            = try  c.decode(String.self,    forKey: .name)
        alternateNames  = (try? c.decode([String].self, forKey: .alternateNames))  ?? []
        species         = (try? c.decode(String.self,   forKey: .species))         ?? ""
        gender          = (try? c.decode(String.self,   forKey: .gender))          ?? ""
        house           = try? c.decode(String.self,    forKey: .house)
        dateOfBirth     = try? c.decode(String.self,    forKey: .dateOfBirth)
        yearOfBirth     = try? c.decode(Int.self,       forKey: .yearOfBirth)
        wizard          = (try? c.decode(Bool.self,     forKey: .wizard))          ?? false
        ancestry        = (try? c.decode(String.self,   forKey: .ancestry))        ?? ""
        eyeColour       = (try? c.decode(String.self,   forKey: .eyeColour))       ?? ""
        hairColour      = (try? c.decode(String.self,   forKey: .hairColour))      ?? ""
        wand            = (try? c.decode(WandDTO.self,  forKey: .wand))            ?? WandDTO()
        patronus        = (try? c.decode(String.self,   forKey: .patronus))        ?? ""
        hogwartsStudent = (try? c.decode(Bool.self,     forKey: .hogwartsStudent)) ?? false
        hogwartsStaff   = (try? c.decode(Bool.self,     forKey: .hogwartsStaff))   ?? false
        actor           = (try? c.decode(String.self,   forKey: .actor))           ?? ""
        alternateActors = (try? c.decode([String].self, forKey: .alternateActors)) ?? []
        alive           = (try? c.decode(Bool.self,     forKey: .alive))           ?? true
        image           = try? c.decode(String.self,    forKey: .image)
    }
}


struct WandDTO: Decodable {
    let wood: String
    let core: String
    let length: Double?

    init(wood: String = "", core: String = "", length: Double? = nil) {
        self.wood   = wood
        self.core   = core
        self.length = length
    }

    var isKnown: Bool { !wood.isEmpty || !core.isEmpty }
}


extension CharacterDTO {
    func toListItem() -> CharacterListItem {
        CharacterListItem(
            id:       id,
            name:     name,
            imageURL: image.flatMap { $0.isEmpty ? nil : URL(string: $0) },
            house:    house?.isEmpty == false ? house : nil,
            alive:    alive
        )
    }

    func toDetail() -> CharacterDetail {
        let wandInfo: CharacterDetail.WandInfo? = wand.isKnown
            ? CharacterDetail.WandInfo(wood: wand.wood, core: wand.core, length: wand.length)
            : nil

        return CharacterDetail(
            id:          id,
            name:        name,
            imageURL:    image.flatMap { $0.isEmpty ? nil : URL(string: $0) },
            status:      alive ? .alive : .dead,
            species:     species.isEmpty  ? "Unknown" : species.capitalized,
            gender: {
                switch gender.lowercased() {
                case "male":   return .male
                case "female": return .female
                default:       return .unknown
                }
            }(),
            house:       house?.isEmpty   == false ? house : nil,
            dateOfBirth: dateOfBirth?.isEmpty == false ? dateOfBirth : nil,
            patronus:    patronus.isEmpty ? nil : patronus.capitalized,
            actor:       actor.isEmpty    ? nil : actor,
            ancestry:    ancestry.isEmpty ? nil : ancestry.capitalized,
            wand:        wandInfo
        )
    }
}
