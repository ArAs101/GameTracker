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

    // Only remember the rawgID, not the game itself. If the game is deleted or no longer matches the filters, the card disappears automatically
    @State private var pickedRawgID: Int?

    // Filters
    @State private var budget: PlaytimeBudget = .any
    @State private var includeUnknownPlaytime = false
    @State private var selectedGenres: Set<String> = []

    // true while RAWG data is being loaded in the background
    @State private var isSyncing = false

    // MARK: - Data

    // Candidate games in the backlog (Planned or Paused)
    private var candidates: [TrackedGame] {
        games.filter {
            $0.status == GameStatus.planned.rawValue
                || $0.status == GameStatus.paused.rawValue
        }
    }

    // Backlog games that match the selected filters
    private var filteredCandidates: [TrackedGame] {
        candidates.filter { matchesFilters($0) }
    }

    private var pickedGame: TrackedGame? {
        guard let pickedRawgID else { return nil }
        return filteredCandidates.first { $0.rawgID == pickedRawgID }
    }

    // Picking again only makes sense if there is another matching game
    private var canPick: Bool {
        guard !filteredCandidates.isEmpty else { return false }
        return pickedGame == nil || filteredCandidates.count > 1
    }

    // All genres within the backlog, for the filter chips
    private var availableGenres: [String] {
        Set(candidates.flatMap { $0.genres ?? [] }).sorted()
    }

    private var isFiltering: Bool {
        budget != .any || !selectedGenres.isEmpty
    }

    // Games whose RAWG data has not been loaded yet
    private var missingMetadataCount: Int {
        candidates.filter { $0.metadataFetchedAt == nil }.count
    }

    // True if any backlog game has loaded data but no reported playtime. Deliberately independent of the genre filter, so the toggle doesn't appear and disappear while filtering
    private var hasUnknownPlaytimeGames: Bool {
        candidates.contains {
            $0.metadataFetchedAt != nil && ($0.playtimeHours ?? 0) == 0
        }
    }

    private func matchesFilters(_ game: TrackedGame) -> Bool {
        matchesBudget(game) && matchesGenres(game)
    }

    private func matchesBudget(_ game: TrackedGame) -> Bool {
        guard budget != .any else { return true }

        // Without RAWG data we can't tell yet, so the game is not "unknown", just not ready
        guard game.metadataFetchedAt != nil else { return false }

        return budget.matches(
            playtimeHours: game.playtimeHours,
            includingUnknown: includeUnknownPlaytime
        )
    }

    private func matchesGenres(_ game: TrackedGame) -> Bool {
        guard !selectedGenres.isEmpty else { return true }

        return !Set(game.genres ?? []).isDisjoint(with: selectedGenres)
    }

    // MARK: - Body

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
                isSyncing = true
                await GameMetadataSync().backfill(games, in: modelContext)
                isSyncing = false
            }
            .onChange(of: availableGenres) { _, newGenres in
                // Drop selected genres that no longer exist in the backlog
                selectedGenres.formIntersection(newGenres)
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
                    .frame(maxWidth: .infinity, alignment: .leading)

                PickFilterView(
                    budget: $budget,
                    includeUnknownPlaytime: $includeUnknownPlaytime,
                    selectedGenres: $selectedGenres,
                    hasunknownPlaytimeGames: hasUnknownPlaytimeGames,
                    availableGenres: availableGenres
                )

                summary

                if let game = pickedGame {
                    NavigationLink {
                        GameDetailView(game: game)
                    } label: {
                        pickedCard(game)
                    }
                    .buttonStyle(.plain)
                    .id(game.rawgID)
                    .transition(.scale(scale: 0.92).combined(with: .opacity))
                }

                pickButton
                pickHint
            }
            .padding()
        }
        // A pick belongs to the filters it was drawn with. Changing them clears it, so an old pick can't reappear
        .onChange(of: budget) { _, _ in forgetPick() }
        .onChange(of: includeUnknownPlaytime) { _, _ in forgetPick() }
        .onChange(of: selectedGenres) { _, _ in forgetPick() }
    }

    // MARK: - Summary

    private var summary: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(summaryText)
                .foregroundStyle(.secondary)

            if let note = metadataNote {
                Text(note)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var summaryText: String {
        let total = candidates.count

        if isFiltering {
            return "Matching games: \(filteredCandidates.count) of \(total)"
        }

        let noun = total == 1 ? "game" : "games"
        return "\(total) \(noun) in your backlog (Status Planned or Paused)"
    }

    // Explains why games without RAWG data are missing from filtered results
    private var metadataNote: String? {
        guard isFiltering, missingMetadataCount > 0 else { return nil }

        let noun = missingMetadataCount == 1 ? "game" : "games"

        return isSyncing
            ? "Loading RAWG data for \(missingMetadataCount) \(noun)..."
            : "Not included: \(missingMetadataCount) \(noun) without RAWG data yet."
    }

    // MARK: - Picking

    private var pickButton: some View {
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
        .disabled(!canPick)
        // Only vibrate for a new pick, not when a pick is cleared
        .sensoryFeedback(
            .selection,
            trigger: pickedRawgID,
            condition: { _, newValue in newValue != nil }
        )
    }

    @ViewBuilder
    private var pickHint: some View {
        if filteredCandidates.isEmpty {
            VStack(spacing: 8) {
                Text("No game in your backlog matches these filters.")
                    .foregroundStyle(.secondary)

                Button("Reset filters") {
                    resetFilters()
                }
            }
        } else if !canPick {
            Text(singleGameHint)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }

    private var singleGameHint: String {
        if isFiltering {
            return "That's the only game matching your filters. Adjust them to have something else to pick from."
        }

        return "That's the only game in your backlog. Set more games to Planned or Paused to have something else to pick from."
    }

    private func pickRandomGame() {
        // Do not pick the same game twice in a row
        let pool = filteredCandidates.count > 1
            ? filteredCandidates.filter { $0.rawgID != pickedRawgID }
            : filteredCandidates

        withAnimation(.spring(duration: 0.4)) {
            pickedRawgID = pool.randomElement()?.rawgID
        }
    }

    private func forgetPick() {
        withAnimation(.easeOut(duration: 0.2)) {
            pickedRawgID = nil
        }
    }

    private func resetFilters() {
        budget = .any
        includeUnknownPlaytime = false
        selectedGenres = []
    }

    // MARK: - Picked game card

    private func pickedCard(_ game: TrackedGame) -> some View {
        HStack(alignment: .top, spacing: 14) {
            GameCoverView(
                url: game.coverImageURL,
                width: 110,
                height: 145,
                cornerRadius: 10
            )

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

            .frame(maxWidth: .infinity, alignment: .leading)
            // Always take the full height of the text
            .fixedSize(horizontal: false, vertical: true)
        }
        .cardStyle()
    }

    // e.g., "80 h average playtime reported on RAWG · Action, RPG"
    private func metadataText(for game: TrackedGame) -> String? {
        var parts: [String] = []

        if let hours = game.playtimeHours, hours > 0 {
            parts.append("\(AppFormat.integer(hours)) h average playtime reported on RAWG")
        } else {
            parts.append("No average playtime reported on RAWG")
        }

        if let genres = game.genres, !genres.isEmpty {
            parts.append(genres.joined(separator: ", "))
        }

        return parts.joined(separator: " · ")
    }
}
