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
        .modelContainer(for: TrackedGame.self)
    }
}
