//
//  GameSearchView.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 22.11.26.
//

import SwiftUI
import SwiftData
import Combine

private final class SearchDebouncer: ObservableObject {
    let input = PassthroughSubject<String, Never>()
    let output: AnyPublisher<String, Never>

    init() {
        output = input
            .debounce(
                for: .milliseconds(500),
                scheduler: DispatchQueue.main
            )
            .eraseToAnyPublisher()
    }
}

struct GameSearchView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query private var trackedGames: [TrackedGame]

    @State private var searchTerm = ""
    @State private var results: [RAWGGame] = []
    @State private var isLoading = false
    @State private var hasSearched = false
    @State private var errorMessage: String?
    @State private var searchTask: Task<Void, Never>?
    @StateObject private var searchDebouncer = SearchDebouncer()
    @State private var lastStartedQuery: String?
    
    // Results per search term while this sheet is open, so repeating a search costs no request
    @State private var searchCache: [String: [RAWGGame]] = [:]
    
    private let rawgService = RAWGService()
    
    private var currentQuery: String {
        searchTerm.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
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
                            startSearch(for: currentQuery, force: true)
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
                }
                .overlay {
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
            }
            .navigationTitle("Add Game")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        searchTask?.cancel()
                        dismiss()
                    }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                RAWGAttributionFooter()
            }
            .errorAlert("Error", message: $errorMessage)
            .onDisappear {
                searchTask?.cancel()
            }
            .onChange(of: currentQuery) { _, newQuery in
                searchTask?.cancel()
                isLoading = false
                lastStartedQuery = nil

                if newQuery.isEmpty {
                    results = []
                    hasSearched = false
                }

                searchDebouncer.input.send(newQuery)
            }
            .onReceive(searchDebouncer.output) { query in
                startSearch(for: query)
            }
        }
    }

    private func startSearch(
        for query: String,
        force: Bool = false
    ) {
        guard query.count >= 2,
              query == currentQuery,
              !isLoading else {
            return
        }

        guard force || lastStartedQuery != query else {
            return
        }

        searchTask?.cancel()
        lastStartedQuery = query
        isLoading = true

        searchTask = Task {
            await searchGames(for: query)
        }
    }



    private func isTracked(_ game: RAWGGame) -> Bool {
        trackedGames.contains {
            $0.rawgID == game.id
        }
    }
    
    private func searchGames(for query: String) async {
        do {
            try Task.checkCancellation()

            let cacheKey = query.lowercased()
            let games: [RAWGGame]

            if let cached = searchCache[cacheKey] {
                games = cached
            } else {
                games = try await rawgService.searchGames(query)
                searchCache[cacheKey] = games
            }

            try Task.checkCancellation()

            guard currentQuery == query else {
                return
            }

            results = games
            hasSearched = true
            isLoading = false

        } catch {
            guard !Task.isCancelled,
                  currentQuery == query else {
                return
            }

            isLoading = false
            errorMessage = error.localizedDescription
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
