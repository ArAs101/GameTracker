//
//  PlaytimeBudget.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 30.11.26.
//


import Foundation

// How much time the user wants to invest, based on RAWG's average playtime
enum PlaytimeBudget: String, CaseIterable, Identifiable {
    case any = "Any"
    case short = "A little"
    case medium = "Some"
    case long = "A lot"

    var id: String { rawValue }

    // Explanation for the UI
    var detail: String {
        switch self {
        case .any: return "any length"
        case .short: return "up to 10 h"
        case .medium: return "10 to 40 h"
        case .long: return "over 40 h"
        }
    }

    // Short label for the filter row, e.g. "Up to 10 h"
    var summary: String {
        switch self {
        case .any: return "Any length"
        case .short: return "Up to 10 h"
        case .medium: return "10 to 40 h"
        case .long: return "Over 40 h"
        }
    }

    // Whether a game with the given average playtime fits this budget
    func matches(playtimeHours hours: Int?) -> Bool {
        if self == .any { return true }

        // Without playtime data we cannot tell, so the game stays in the pool and the card says so
        guard let hours, hours > 0 else { return true }

        switch self {
        case .any: return true
        case .short: return hours <= 10
        case .medium: return hours > 10 && hours <= 40
        case .long: return hours > 40
        }
    }
}
