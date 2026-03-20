    //
    //  CharacterListViewModel.swift
    //  HarryPotterApp
    //
    //  Created by Aleksa Vlaski on 13. 3. 2026..
    //

    import Foundation
    import Combine

    @MainActor
    final class CharacterListViewModel: ObservableObject {


        @Published var items: [CharacterListItem] = []
        @Published var searchQuery: String = ""
        @Published var isLoading: Bool = false
        @Published var isRefreshing: Bool = false
        @Published var errorMessage: String? = nil


        var filteredItems: [CharacterListItem] {
            guard !searchQuery.trimmingCharacters(in: .whitespaces).isEmpty else {
                return items
            }
            return items.filter {
                $0.name.localizedCaseInsensitiveContains(searchQuery)
            }
        }

        var hasNoResults: Bool {
            !searchQuery.isEmpty && filteredItems.isEmpty && !isLoading
        }


         let repository: CharacterRepositoryProtocol
        
        init(repository: CharacterRepositoryProtocol? = nil) {
            self.repository = repository ?? CharacterRepository()
        }


        func loadCharacters() async {
            guard items.isEmpty else { return }
            guard !isLoading, !isRefreshing else { return }
            isLoading = true
            errorMessage = nil
            await performFetch()
            isLoading = false
        }

        func refresh() async {
            guard !isLoading else { return }
            isRefreshing = true
            errorMessage = nil
            repository.clearCache()
            await performFetch()
            isRefreshing = false
        }

        func retry() async {
            await loadCharacters()
        }


        private func performFetch() async {
            do {
                items = try await repository.fetchAllCharacters()
            } catch {
                errorMessage = (error as? APIError)?.errorDescription
                    ?? error.localizedDescription
            }
        }
    }
