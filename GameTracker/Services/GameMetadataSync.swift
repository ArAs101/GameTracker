//
//  GameMetadataSync.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 30.11.26.
//


import Foundation
import SwiftData

/// Fetches playtime and genres from RAWG and saves them locally
struct GameMetadataSync {
    private let service = RAWGService()

    func refresh(_ game: TrackedGame, in context: ModelContext) async throws {
        let detail = try await service.fetchGameDetail(id: game.rawgID)

        game.playtimeHours = detail.playtime
        game.genres = detail.genres?.map(\.name) ?? []
        game.metadataFetchedAt = .now

        try context.save()
    }
    
    // Fills all games without metadaten. Failed games will be retried at the next iteration
    func backfill(_ games: [TrackedGame], in context: ModelContext) async {
        for game in games where game.metadataFetchedAt == nil {
            if Task.isCancelled { break }
            try? await refresh(game, in: context)
        }
    }
}
