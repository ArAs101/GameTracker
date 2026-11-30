//
//  RAWGService.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 22.11.26.
//

import Foundation

enum RAWGError: LocalizedError {
    case missingAPIKey
    case invalidURL
    case invalidResponse
    case httpError(Int)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "RAWG API key is missing."
        case .invalidURL:
            return "Invalid request URL."
        case .invalidResponse:
            return "Invalid server response."
        case .httpError(let status):
            return "RAWG returned HTTP \(status)."
        }
    }
}

struct RAWGService {
    private let baseURL = "https://api.rawg.io/api"

    func searchGames(_ searchTerm: String) async throws -> [RAWGGame] {
        let response: RAWGSearchResponse = try await request(
            path: "games",
            queryItems: [
                URLQueryItem(name: "search", value: searchTerm),
                URLQueryItem(name: "page_size", value: "10")
            ]
        )

        return response.results
    }

    // Fetches detail data for a game
    func fetchGameDetail(id: Int) async throws -> RAWGGameDetail {
        try await request(path: "games/\(id)")
    }
    
    private func request<T: Decodable>(
        path: String,
        queryItems: [URLQueryItem] = []
    ) async throws -> T {
        guard let apiKey = Bundle.main.object(
            forInfoDictionaryKey: "RAWG_API_KEY"
        ) as? String,
              !apiKey.isEmpty,
              !apiKey.contains("$(") else {
            throw RAWGError.missingAPIKey
        }

        guard var components = URLComponents(
            string: "\(baseURL)/\(path)"
        ) else {
            throw RAWGError.invalidURL
        }

        components.queryItems = [
            URLQueryItem(name: "key", value: apiKey)
        ] + queryItems

        guard let url = components.url else {
            throw RAWGError.invalidURL
        }

        RAWGRequestLog.record(path: path)
        let (data, response) = try await URLSession.shared.data(
            from: url
        )

        guard let httpResponse = response as? HTTPURLResponse else {
            throw RAWGError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw RAWGError.httpError(httpResponse.statusCode)
        }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        return try decoder.decode(T.self, from: data)
    }
}
