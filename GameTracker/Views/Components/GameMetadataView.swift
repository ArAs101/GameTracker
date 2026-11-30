//
//  GameMetadataView.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 30.11.26.
//


import SwiftUI

// Average playtime and genres of a game, read from the local copy of the RAWG data
struct GameMetadataView: View {
    let game: TrackedGame

    // true if loading failed and there is nothing stored to show
    let loadFailed: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            playtimeRow

            if let genres = game.genres, !genres.isEmpty {
                Divider()

                genreSection(genres)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
}
