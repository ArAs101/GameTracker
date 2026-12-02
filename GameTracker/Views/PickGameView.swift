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
    @State private var selectedGenres: Set<String> = []
    @State private var showingFilters = false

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
    
    // Genres that still have at least one game after the time filter. Used to dim chips that would lead nowhere
    private var genresWithinBudget: Set<String> {
        var result: Set<String> = []

        for game in candidates where budget.matches(playtimeHours: game.playtimeHours) {
            result.formUnion(game.genres ?? [])
        }

        return result
    }
    
    private var isFiltering: Bool {
        budget != .any || !selectedGenres.isEmpty
    }

    // Games whose RAWG data has not been loaded yet
    private var missingMetadataCount: Int {
        candidates.filter { $0.metadataFetchedAt == nil }.count
    }

    private func matchesFilters(_ game: TrackedGame) -> Bool {
        budget.matches(playtimeHours: game.playtimeHours) && matchesGenres(game)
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
            .sheet(isPresented: $showingFilters) {
                PickFilterView(
                    budget: $budget,
                    selectedGenres: $selectedGenres,
                    availableGenres: availableGenres,
                    genresWithinBudget: genresWithinBudget
                )
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if candidates.isEmpty {
                    RAWGAttributionFooter()
                } else {
                    bottomBar
                }
            }
        }
    }

    private var content: some View {
        ScrollView {
            VStack(spacing: 20) {
                filterRow
                result
            }
            .padding()
        }
        // A pick belongs to the filters it was drawn with. Changing them clears it, so an old pick can't reappear
        .onChange(of: budget) { _, _ in forgetPick() }
        .onChange(of: selectedGenres) { _, _ in forgetPick() }
    }

    // MARK: - Filter row

    private var filterRow: some View {
        Button {
            showingFilters = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "line.3.horizontal.decrease")
                    .foregroundStyle(.secondary)

                VStack(alignment: .leading, spacing: 2) {
                    Text(filterTitle)
                        .foregroundStyle(.primary)
                        .lineLimit(1)

                    Text(filterSubtitle)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.right")
                    .font(.footnote)
                    .foregroundStyle(.tertiary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle()
        }
        .buttonStyle(.plain)
    }

    // e.g., "Up to 10 h · Action, RPG"
    private var filterTitle: String {
        let genres = selectedGenres.isEmpty
            ? "All genres"
            : selectedGenres.sorted().joined(separator: ", ")

        return "\(budget.summary) · \(genres)"
    }

    private var filterSubtitle: String {
        if isSyncing, missingMetadataCount > 0 {
            let noun = missingMetadataCount == 1 ? "game" : "games"
            return "Updating data for \(missingMetadataCount) \(noun)..."
        }

        let total = candidates.count

        if isFiltering {
            return "\(filteredCandidates.count) of \(total) games match"
        }

        let noun = total == 1 ? "game" : "games"
        return "\(total) \(noun) in your backlog"
    }

    // MARK: - Result

    @ViewBuilder
    private var result: some View {
        if let game = pickedGame {
            NavigationLink {
                GameDetailView(game: game)
            } label: {
                pickedCard(game)
            }
            .buttonStyle(.plain)
            .id(game.rawgID)
            .transition(.scale(scale: 0.92).combined(with: .opacity))
        } else if filteredCandidates.isEmpty {
            noMatchHint
        } else {
            introText
        }
    }

    private var introText: some View {
        Text("Not sure what to play next? Let's pick something from your backlog.")
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)
            .padding(.top, 24)
    }

    private var noMatchHint: some View {
        VStack(spacing: 12) {
            Text("No game in your backlog matches these filters.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button("Reset filters") {
                resetFilters()
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 24)
    }

    // MARK: - Bottom bar

    private var bottomBar: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                pickButton

                if !canPick, !filteredCandidates.isEmpty {
                    Text(singleGameHint)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .padding(.horizontal)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity)
            .background(.regularMaterial)
            .overlay(alignment: .top) { Divider() }

            RAWGAttributionFooter()
        }
    }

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

    private var singleGameHint: String {
        isFiltering
            ? "That's the only game matching your filters."
            : "That's the only game in your backlog."
    }

    // MARK: - Picking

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

                Text(metadataText(for: game))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            // Always take the full height of the text
            .fixedSize(horizontal: false, vertical: true)
        }
        .cardStyle()
    }

    // e.g., "80 h on average · Action, RPG"
    private func metadataText(for game: TrackedGame) -> String {
        var parts: [String] = []

        if let hours = game.playtimeHours, hours > 0 {
            parts.append("\(AppFormat.integer(hours)) h on average")
        } else {
            parts.append("No average playtime reported on RAWG")
        }

        if let genres = game.genres, !genres.isEmpty {
            parts.append(genres.joined(separator: ", "))
        }

        return parts.joined(separator: " · ")
    }
}
