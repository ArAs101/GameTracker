//
//  GameMetadataView.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 30.11.26.
//


import SwiftUI
import SwiftData

// Average playtime and genres of a game. Loads the data from RAWG if it is not stored yet
struct GameMetadataView: View {
    let game: TrackedGame

    @Environment(\.modelContext) private var modelContext

    @State private var loadFailed = false

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            playtimeRow

            Divider()
            
            if let genres = game.genres, !genres.isEmpty {
                genreSection(genres)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .task(id: game.rawgID) {
            await loadIfNeeded()
        }
    }

    private var playtimeRow: some View {
        HStack {
            Text("Average playtime")
                .font(.headline)

            Spacer()

            Text(playtimeText)
        }
    }

    private var playtimeText: String {
        guard game.metadataFetchedAt != nil else {
            return loadFailed ? "Unavailable" : "Loading..."
        }

        guard let hours = game.playtimeHours, hours > 0 else {
            return "Not reported"
        }

        return "\(AppFormat.integer(hours)) h"
    }

    private func genreSection(_ genres: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Genres")
                .font(.headline)

            FlowLayout(spacing: 8) {
                ForEach(genres, id: \.self) { genre in
                    Text(genre)
                        .font(.subheadline)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.gray.opacity(0.15), in: Capsule())
                }
            }
        }
    }

    private func loadIfNeeded() async {
        guard game.metadataFetchedAt == nil else { return }

        loadFailed = false

        do {
            try await GameMetadataSync().refresh(game, in: modelContext)
        } catch {
            // A cancelled task (e.g., after a tab switch) is not a failure
            if !Task.isCancelled {
                loadFailed = true
            }
        }
    }
}
