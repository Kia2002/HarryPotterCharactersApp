//
//  CharacterListItem.swift
//  HarryPotterApp
//
//  Created by Aleksa Vlaski on 13. 3. 2026..
//

import Foundation

struct CharacterListItem: Identifiable, Hashable {
    let id: String
    let name: String
    let imageURL: URL?
    let house: String?
    let alive: Bool
}
