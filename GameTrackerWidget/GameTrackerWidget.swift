//
//  GameTrackerWidget.swift
//  GameTrackerWidget
//
//  Created by Armin Assadzadeh on 08.12.26.
//

import WidgetKit
import SwiftUI

// One moment in the widget's timeline
struct GameEntry: TimelineEntry {
    let date: Date
    let games: [WidgetGame]
}

// Tells WidgetKit what to show
struct GameProvider: TimelineProvider {
    // Shown while the widget is loading, e.g. in the widget gallery
    func placeholder(in context: Context) -> GameEntry {
        GameEntry(date: .now, games: [
            WidgetGame(title: "Elden Ring", status: "Playing"),
            WidgetGame(title: "Hades", status: "Planned")
        ])
    }

    func getSnapshot(in context: Context, completion: @escaping (GameEntry) -> Void) {
        completion(GameEntry(date: .now, games: WidgetStore.load()))
    }

    // The app asks WidgetKit for a reload whenever its games change, so the widget never needs to refresh on its own
    func getTimeline(in context: Context, completion: @escaping (Timeline<GameEntry>) -> Void) {
        let entry = GameEntry(date: .now, games: WidgetStore.load())
        completion(Timeline(entries: [entry], policy: .never))
    }
}

struct GameTrackerWidgetEntryView: View {
    let entry: GameEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("My Games", systemImage: "gamecontroller")
                .font(.caption)
                .foregroundStyle(.secondary)

            if entry.games.isEmpty {
                Text("Open GameTracker to add your games.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(entry.games, id: \.self) { game in
                    HStack {
                        Text(game.title)
                            .font(.subheadline)
                            .bold()
                            .lineLimit(1)

                        Spacer(minLength: 8)

                        Text(game.status)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct GameTrackerWidget: Widget {
    let kind = "GameTrackerWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: GameProvider()) { entry in
            GameTrackerWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("My Games")
        .description("Shows a few of your tracked games and their status.")
        .supportedFamilies([.systemMedium])
    }
}

#Preview(as: .systemMedium) {
    GameTrackerWidget()
} timeline: {
    GameEntry(date: .now, games: [
        WidgetGame(title: "Elden Ring", status: "Playing"),
        WidgetGame(title: "Hades", status: "Planned"),
        WidgetGame(title: "Celeste", status: "Completed")
    ])
}
