//
//  PickGameView.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 29.11.26.
//

import SwiftUI
import SwiftData

struct PickGameView: View {
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \TrackedGame.title)
    private var games: [TrackedGame]

    // Only remember the rawgID, not the game itself. In case the game is deleted or its status changes, the Card disappears automatically
    @State private var pickedRawgID: Int?

    // Candidate games to pick from
    private var candidates: [TrackedGame] {
        games.filter {
            $0.status == GameStatus.planned.rawValue
                || $0.status == GameStatus.paused.rawValue
        }
    }

    private var pickedGame: TrackedGame? {
        guard let pickedRawgID else { return nil }
        return candidates.first { $0.rawgID == pickedRawgID }
    }

    var body: some View {
        NavigationStack {
            Group {
                if candidates.isEmpty {
                    ContentUnavailableView(
                        "No games to pick from",
                        systemImage: "dice",
                        description: Text(
                            "Set a game's status to Planned or Paused to include it here."
                        )
                    )
                } else {
                    content
                }
            }
            .task {
                await GameMetadataSync().backfill(games, in: modelContext)
            }
            .navigationTitle("Pick a Game for me")
            .navigationBarTitleDisplayMode(.large)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                RAWGAttributionFooter()
            }
        }
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Don't know what to play next in your backlog? Let's remind you of a game you might've forgotten about!")
                
                Divider()
                
                Spacer()
                
                Text(
                    "\(candidates.count == 1 ? "There is only one game" : "There are \(candidates.count) games") in your backlog (Status must be set to Planned or Paused) to pick..."
                )
                .foregroundStyle(.secondary)

                if let game = pickedGame {
                    NavigationLink {
                        GameDetailView(game: game)
                    } label: {
                        pickedCard(game)
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    pickRandomGame()
                } label: {
                    Label(
                        pickedGame == nil ? "Pick a game for me" : "Pick again",
                        systemImage: "dice"
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
            .padding()
        }
    }

    private func pickedCard(_ game: TrackedGame) -> some View {
        HStack(spacing: 14) {
            AsyncImage(
                url: game.coverURL.flatMap { URL(string: $0) }
            ) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Image(systemName: "gamecontroller.fill")
                    .font(.largeTitle)
                    .foregroundStyle(.secondary)
            }
            .frame(width: 110, height: 145)
            .clipped()
            .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 6) {
                Text(game.title)
                    .font(.title3)
                    .bold()

                Text(game.releaseYear)
                    .foregroundStyle(.secondary)

                Text("Status: \(game.displayStatus)")
                    .font(.subheadline)
                if let details = metadataText(for: game) {
                    Text(details)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(12)
        .background(
            Color.gray.opacity(0.08),
            in: RoundedRectangle(cornerRadius: 12)
        )
    }

    private func pickRandomGame() {
        // Do not pick the same game twice in a row
        let pool = candidates.count > 1
            ? candidates.filter { $0.rawgID != pickedRawgID }
            : candidates

        pickedRawgID = pool.randomElement()?.rawgID
    }
    
    /// e.g., "80 h average playtime · Action, RPG"
    private func metadataText(for game: TrackedGame) -> String? {
        var parts: [String] = []

        if let hours = game.playtimeHours, hours > 0 {
            parts.append("\(AppFormat.integer(hours)) h average playtime")
        } else {
            parts.append("No average playtime reported on RAWG")
        }

        if let genres = game.genres, !genres.isEmpty {
            parts.append(genres.joined(separator: ", "))
        }

        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }}
