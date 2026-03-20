//
//  CharacterDetailViewModel.swift
//  HarryPotterApp
//
//  Created by Aleksa Vlaski on 13. 3. 2026..
//

import Foundation
import Combine
@MainActor
final class CharacterDetailViewModel: ObservableObject {


    @Published var detail: CharacterDetail? = nil
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil


    private let repository: CharacterRepositoryProtocol
    private let characterName: String

    init(
        characterName: String,
        repository: CharacterRepositoryProtocol
    ) {
        self.characterName = characterName
        self.repository = repository
    }


    func loadDetail() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil

        do {
            detail = try await repository.fetchCharacterDetail(name: characterName)
        } catch {
            errorMessage = (error as? APIError)?.errorDescription
                ?? error.localizedDescription
        }

        isLoading = false
    }

    func retry() async {
        await loadDetail()
    }
}

