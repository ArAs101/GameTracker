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
    
    var ratingBreakdown: [RAWGRatingBucket] {
        (ratings ?? []).sorted { $0.sortOrder < $1.sortOrder }
    }
    
    var hasBreakdown: Bool {
        ratingBreakdown.contains { $0.count > 0 }
    }
}

struct RAWGRatingBucket: Decodable, Sendable, Identifiable {
    let title: String
    let count: Int

    var id: String { title }

    var sortOrder: Int {
        ["exceptional", "recommended", "meh", "skip"]
            .firstIndex(of: title.lowercased()) ?? .max
    }
}
