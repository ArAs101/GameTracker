//
//  GameMetadataSync.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 30.11.26.
//


import Foundation
import SwiftData

// Fetches playtime genres and community rating from RAWG and saves them locally
struct GameMetadataSync {
    private let service = RAWGService()

    func refresh(_ game: TrackedGame, in context: ModelContext) async throws {
        let detail = try await service.fetchGameDetail(id: game.rawgID)

        game.playtimeHours = detail.playtime
        game.genres = detail.genres?.map(\.name) ?? []
        
        game.communityRating = detail.rating
        game.communityRatingsCount = detail.totalRatings ?? 0
        game.ratingBreakdown = detail.ratingBreakdown
        
        game.metadataFetchedAt = .now

        try context.save()
    }
    
    // Fills all games whose data is missing or stale. Failed games will be retried the next time
    func backfill(_ games: [TrackedGame], in context: ModelContext) async {
        for game in games where game.needsMetadataRefresh {
            if Task.isCancelled { break }

            do {
                try await refresh(game, in: context)
            } catch {
                // Offline, invalid key or used-up API quota would fail for every other game too. Stop instead of sending one failing request per game to save on API requests
                if isGlobalFailure(error) { break }
            }
        }
    }

    private func isGlobalFailure(_ error: Error) -> Bool {
        if error is URLError { return true }

        guard let rawgError = error as? RAWGError else { return false }

        switch rawgError {
        case .missingAPIKey:
            return true
            
            // It's unclear what error code would be returned if the API quota is used up, so below are some likely status codes enumerated to be returned
        case .httpError(let status):
            return status == 401 || status == 403 || status == 429
        case .invalidURL, .invalidResponse:
            return false
        }
    }
}
