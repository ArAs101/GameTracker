//
//  RAWGGameDetail.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 29.11.26.
//

import Foundation

struct RAWGGameDetail: Decodable, Sendable {
    let rating: Double?
    let ratingsCount: Int?
    let ratings: [RAWGRatingBucket]?
    let playtime: Int?
    let genres: [RAWGGenre]?
    var ratingBreakdown: [RAWGRatingBucket] {
        (ratings ?? []).sorted { $0.sortOrder < $1.sortOrder }
    }
    var hasBreakdown: Bool {
        ratingBreakdown.contains { $0.count > 0 }
    }

    // Total number of Ratings = Sum of the Categories Fallback: ratings_count
    var totalRatings: Int? {
        let sum = (ratings ?? []).reduce(0) { $0 + $1.count }
        return sum > 0 ? sum : ratingsCount
    }
}

// One Rating Category, e.g., "exceptional" with 1,010 ratings
struct RAWGRatingBucket: Decodable, Sendable, Identifiable {
    let title: String
    let count: Int

    var id: String { title }

    var sortOrder: Int {
        ["exceptional", "recommended", "meh", "skip"]
            .firstIndex(of: title.lowercased()) ?? .max
    }
}

struct RAWGGenre: Decodable, Sendable, Identifiable {
    let id: Int
    let name: String
}
