//
//  GameTrackerApp.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 22.11.26.
//

import SwiftUI
import SwiftData

@main
struct GameTrackerApp: App {
    // Keeps the database in the app's own folder. The widget gets its data through the App Group instead
    private let container: ModelContainer = {
        do {
            return try ModelContainer(
                for: TrackedGame.self,
                configurations: ModelConfiguration(groupContainer: .none)
            )
        } catch {
            fatalError("Could not open the database: \(error)")
        }
    }()

    init() {
        // The default shared cache is small, so large cover images are dropped or never stored. Therefore, we increase it
        URLCache.shared = URLCache(
            memoryCapacity: 50 * 1024 * 1024,
            diskCapacity: 200 * 1024 * 1024
        )
    }

    var body: some Scene {
        WindowGroup {
            RootTabView()
        }
        .modelContainer(container)
    }
}
