//
//  TrackedGame.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 22.11.26.
//

import Foundation
import SwiftData

@Model
final class TrackedGame {
    var rawgID: Int
    var title: String
    var releaseDate: String?
    var coverURL: String?

    var status: String
    var rating: Int
    
    // RAWG metadata
    var playtimeHours: Int?
    var genres: [String]?
    var metadataFetchedAt: Date?
    
    // Community rating from RAWG. communityRatingsCount stays nil until the rating was fetched once
    var communityRating: Double?
    var communityRatingsCount: Int?
    var ratingBreakdown: [RAWGRatingBucket]?
    
    init(from game: RAWGGame) {
        self.rawgID = game.id
        self.title = game.name
        self.releaseDate = game.released
        self.coverURL = game.backgroundImage?.absoluteString

        self.status = "-"
        self.rating = 0
    }

    var releaseYear: String {
        AppFormat.releaseYear(from: releaseDate)
    }
    
    // Status for display, "-" if none is set
    var displayStatus: String {
        status.isEmpty ? "-" : status
    }
    
    // Cover as URL (stored as String)
    var coverImageURL: URL? {
        coverURL.flatMap { URL(string: $0) }
    }
    
    // True if RAWG data is missing, was stored before ratings were cached, or is older than two days
    var needsMetadataRefresh: Bool {
        guard let fetchedAt = metadataFetchedAt, communityRatingsCount != nil else {
            return true
        }

        let maxAge: TimeInterval = 2 * 24 * 60 * 60
        return Date.now.timeIntervalSince(fetchedAt) > maxAge
    }
}
