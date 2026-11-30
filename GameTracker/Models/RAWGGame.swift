//
//  RAWGGame.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 22.11.26.
//

import Foundation

struct RAWGGame: Identifiable, Decodable, Sendable {
    let id: Int
    let name: String
    let released: String?
    let backgroundImage: URL?

    var releaseYear: String {
        AppFormat.releaseYear(from: released)
    }
}

struct RAWGSearchResponse: Decodable, Sendable {
    let results: [RAWGGame]
}
