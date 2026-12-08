//
//  RootTabView.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 29.11.26.
//

import SwiftUI
import SwiftData
import WidgetKit

struct RootTabView: View {
    @Query(sort: \TrackedGame.title)
    private var games: [TrackedGame]

    // What the widget shows: the first five games of the list with their status
    private var widgetGames: [WidgetGame] {
        games.prefix(5).map {
            WidgetGame(title: $0.title, status: $0.displayStatus)
        }
    }

    var body: some View {
        TabView {
            ContentView()
                .tabItem {
                    Label("My Games", systemImage: "gamecontroller")
                }

            PickGameView()
                .tabItem {
                    Label("Pick", systemImage: "dice")
                }
        }
        // Keeps the widget in sync with the list, also right after launch
        .onChange(of: widgetGames, initial: true) { _, newGames in
            WidgetStore.save(newGames)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }
}
