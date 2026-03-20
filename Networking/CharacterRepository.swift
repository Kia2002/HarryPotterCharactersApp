import Foundation


enum APIError: LocalizedError {
    case invalidURL
    case networkError(Error)
    case decodingError(Error)
    case notFound
    case serverError(Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL:          return "Invalid URL."
        case .networkError(let e): return "Network error: \(e.localizedDescription)"
        case .decodingError:       return "Failed to parse data from server."
        case .notFound:            return "Character not found."
        case .serverError(let c):  return "Server error (code \(c))."
        }
    }
}


@MainActor
protocol CharacterRepositoryProtocol {
    func fetchAllCharacters() async throws -> [CharacterListItem]
    func fetchCharacterDetail(name: String) async throws -> CharacterDetail
    func clearCache()
}


@MainActor
final class CharacterRepository: CharacterRepositoryProtocol {

    private let session: URLSession
    private let baseURL = "https://hp-api.onrender.com/api"
    private var cachedDTOs: [CharacterDTO]? = nil

    init(session: URLSession = .shared) {
        self.session = session
    }

    func fetchAllCharacters() async throws -> [CharacterListItem] {
        let dtos = try await fetchAllDTOs()
        var seen = Set<String>()
        let unique = dtos.filter { seen.insert($0.name).inserted }
        return unique.map { $0.toListItem() }
    }

    func fetchCharacterDetail(name: String) async throws -> CharacterDetail {
        let dtos = try await fetchAllDTOs()
        guard let dto = dtos.first(where: {
            $0.name.lowercased() == name.lowercased()
        }) else {
            throw APIError.notFound
        }
        return dto.toDetail()
    }

    func clearCache() {
        cachedDTOs = nil
    }


    private func fetchAllDTOs() async throws -> [CharacterDTO] {
        if let cached = cachedDTOs {
            print("Vraćam keširane podatke")
            return cached
        }
        print("Fetchujem sa API-ja")
        let url = try makeURL("\(baseURL)/characters")
        let dtos: [CharacterDTO] = try await fetch(url: url)
        cachedDTOs = dtos
        return dtos
    }

    private func makeURL(_ string: String) throws -> URL {
        guard let url = URL(string: string) else { throw APIError.invalidURL }
        return url
    }

    private func fetch<T: Decodable>(url: URL) async throws -> T {
        let data: Data
        let response: URLResponse

        do {
            (data, response) = try await session.data(from: url)
        } catch {
            throw APIError.networkError(error)
        }

        if let http = response as? HTTPURLResponse {
            switch http.statusCode {
            case 200...299: break
            case 404:       throw APIError.notFound
            default:        throw APIError.serverError(http.statusCode)
            }
        }

        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.decodingError(error)
        }
    }
}
