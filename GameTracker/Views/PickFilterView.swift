//
//  PickFilterView.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 30.11.26.
//


import SwiftUI

// Filter controls of the pick screen: time budget and genres
struct PickFilterView: View {
    @Binding var budget: PlaytimeBudget
    @Binding var includeUnknownPlaytime: Bool
    @Binding var selectedGenres: Set<String>
    
    // Backlog games (matching the genre filter) without playtime data
    let hasunknownPlaytimeGames: Bool
    let availableGenres: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            timeSection

            if !availableGenres.isEmpty {
                genreSection
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
    }

    // MARK: - Time
    private var timeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("How much time do you want to invest in a new game?")
                .font(.headline)

            Picker("Time budget", selection: $budget) {
                ForEach(PlaytimeBudget.allCases) { option in
                    Text(option.rawValue).tag(option)
                }
            }
            .pickerStyle(.segmented)

            Text("Average playtime: \(budget.detail)")
                .font(.footnote)
                .foregroundStyle(.secondary)
            
            if showsUnknownPlaytimeToggle {
                Toggle(
                    "Include games without playtime data",
                    isOn: $includeUnknownPlaytime
                )
                .font(.subheadline)
            }
        }
    }
    
    // Only relevant if a time budget is set and there are games it could hide
        private var showsUnknownPlaytimeToggle: Bool {
            budget != .any && hasunknownPlaytimeGames
        }
    
    // MARK: - Genres
    private var genreSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Genres")
                .font(.headline)
            FlowLayout(spacing: 8) {
                ForEach(availableGenres, id: \.self) { genre in
                    FilterChip(
                        title: genre,
                        isSelected: selectedGenres.contains(genre)
                    ) {
                        toggle(genre)
                    }
                }
            }
        }
    }

    private func toggle(_ genre: String) {
        if selectedGenres.contains(genre) {
            selectedGenres.remove(genre)
        } else {
            selectedGenres.insert(genre)
        }
    }
}
