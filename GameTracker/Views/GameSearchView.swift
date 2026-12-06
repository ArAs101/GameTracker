//
//  GameSearchView.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 22.11.26.
//

import SwiftUI
import SwiftData

struct GameSearchView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query private var trackedGames: [TrackedGame]

    @State private var searchTerm = ""
    @State private var results: [RAWGGame] = []
    @State private var isLoading = false
    @State private var hasSearched = false
    @State private var errorMessage: String?

    // Results per search term while this sheet is open, so repeating a search costs no request
    @State private var searchCache: [String: [RAWGGame]] = [:]

    private let rawgService = RAWGService()

    private var currentQuery: String {
        searchTerm.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Search field is permanently visible
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.secondary)

                    TextField("Search games", text: $searchTerm)
                        .autocorrectionDisabled()
                        .submitLabel(.search)
                        .onSubmit {
                            searchNow()
                        }
                }
                .padding(12)
                .background(
                    Color(.secondarySystemBackground),
                    in: RoundedRectangle(cornerRadius: 12)
                )
                .padding(.horizontal)
                .padding(.vertical, 10)

                // List of results
                List {
                    ForEach(results) { game in
                        resultRow(game)
                    }
                }
                .overlay {
                    emptyState
                }
            }
            .navigationTitle("Add Game")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                RAWGAttributionFooter()
            }
            .errorAlert("Error", message: $errorMessage)
            // Runs on every change of the search text. SwiftUI cancels the previous run automatically, also when the sheet closes
            .task(id: currentQuery) {
                await searchAfterTyping()
            }
        }
    }

    // MARK: - Rows and empty state

    private func resultRow(_ game: RAWGGame) -> some View {
        HStack(spacing: 12) {
            GameCoverView(url: game.backgroundImage, width: 60, height: 75)

            VStack(alignment: .leading, spacing: 6) {
                Text(game.name)
                    .font(.headline)

                Text(game.releaseYear)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 4)

            Button {
                addGame(game)
            } label: {
                Image(
                    systemName: isTracked(game)
                        ? "checkmark.circle.fill"
                        : "plus.circle"
                )
                .font(.title2)
            }
            .disabled(isTracked(game))
            .buttonStyle(.borderless)
        }
        .padding(.vertical, 4)
    }

    // Shown on top of the list while there are no results
    @ViewBuilder
    private var emptyState: some View {
        if results.isEmpty {
            if isLoading {
                ProgressView("Searching games...")
            } else {
                ContentUnavailableView(
                    hasSearched
                        ? "No games found"
                        : "Search for a game",
                    systemImage: "magnifyingglass",
                    description: Text(
                        hasSearched
                            ? "Try another search term."
                            : "Enter a game title to search RAWG."
                    )
                )
            }
        }
    }

    // MARK: - Searching

    // Called for every change of the search text. Waits until the user pauses typing
    private func searchAfterTyping() async {
        let query = currentQuery
        isLoading = false

        if query.isEmpty {
            results = []
            hasSearched = false
        }

        guard query.count >= 2 else { return }

        // A new keystroke cancels this task while it sleeps. Task.sleep then throws, and we stop here
        do {
            try await Task.sleep(for: .milliseconds(500))
        } catch {
            return
        }

        await search(for: query)
    }

    // Return key: search right away without waiting
    private func searchNow() {
        let query = currentQuery
        guard query.count >= 2 else { return }

        Task {
            await search(for: query)
        }
    }

    // Asks the cache first, then RAWG. Results are only shown if they still belong to the text in the field
    private func search(for query: String) async {
        let cacheKey = query.lowercased()

        if let cached = searchCache[cacheKey] {
            results = cached
            hasSearched = true
            return
        }
        
        isLoading = true

        do {
            // The request runs in its own Task, so further typing does not cancel it. RAWG has most likely counted it already, so we keep its answer in the cache
            let games = try await Task {
                try await rawgService.searchGames(query)
            }.value
            
            searchCache[cacheKey] = games

            // The user may have kept typing while waiting for RAWG
            guard query == currentQuery else { return }

            results = games
            hasSearched = true
            isLoading = false
        } catch {
            // A search cancelled by further typing is not an error
            guard !Task.isCancelled, query == currentQuery else { return }

            isLoading = false
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Adding

    private func isTracked(_ game: RAWGGame) -> Bool {
        trackedGames.contains {
            $0.rawgID == game.id
        }
    }

    private func addGame(_ game: RAWGGame) {
        guard !isTracked(game) else { return }

        let trackedGame = TrackedGame(from: game)
        modelContext.insert(trackedGame)

        do {
            try modelContext.save()
        } catch {
            modelContext.delete(trackedGame)
            errorMessage = error.localizedDescription
            return
        }

        // Load playtime, genres and rating right away, so the game is complete everywhere
        Task {
            try? await GameMetadataSync().refresh(trackedGame, in: modelContext)
        }
    }
}
