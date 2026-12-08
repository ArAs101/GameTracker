//
//  WidgetStore.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 08.12.26.
//

import Foundation

// One game as the widget shows it
struct WidgetGame: Codable, Hashable {
    let title: String
    let status: String
}

// Hands the games from the app to the widget. Both run as separate programs, so they share data through an App Group
enum WidgetStore {
    // Must match the App Group in Signing & Capabilities of both targets
    static let appGroup = "group.HCW.GameTracker"

    private static let key = "widgetGames"

    static func save(_ games: [WidgetGame]) {
        guard let data = try? JSONEncoder().encode(games) else { return }
        UserDefaults(suiteName: appGroup)?.set(data, forKey: key)
    }

    static func load() -> [WidgetGame] {
        guard let data = UserDefaults(suiteName: appGroup)?.data(forKey: key),
              let games = try? JSONDecoder().decode([WidgetGame].self, from: data) else {
            return []
        }
        return games
    }
}
