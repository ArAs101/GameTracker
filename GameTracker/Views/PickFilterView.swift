//
//  PickFilterView.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 30.11.26.
//


import SwiftUI

// Filter sheet of the pick screen: time budget and genres
struct PickFilterView: View {
    @Binding var budget: PlaytimeBudget
    @Binding var selectedGenres: Set<String>
    let availableGenres: [String]
    
    // Genres that still have at least one game after the time filter
    let genresWithinBudget: Set<String>
    
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                timeSection

                if !availableGenres.isEmpty {
                    genreSection
                }

                resetSection
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    // MARK: - Time

    private var timeSection: some View {
        Section {
            Picker("Time budget", selection: $budget) {
                ForEach(PlaytimeBudget.allCases) { option in
                    Text(option.rawValue).tag(option)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
        } header: {
            Text("How much time do you want to invest?")
        } footer: {
            Text("Average playtime: \(budget.detail)")
        }
    }

    // MARK: - Genres

    private var genreSection: some View {
        Section {
            FlowLayout(spacing: 8) {
                ForEach(availableGenres, id: \.self) { genre in
                    FilterChip(
                        title: genre,
                        isSelected: selectedGenres.contains(genre),
                        isAvailable: genresWithinBudget.contains(genre)
                    ) {
                        toggle(genre)
                    }
                }
            }
            .padding(.vertical, 4)
        } header: {
            Text("Genres")
        } footer: {
            if selectedGenres.count > 1 {
                Text("A game matches if it has at least one of the selected genres.")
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

    // MARK: - Reset

    private var resetSection: some View {
        Section {
            Button("Reset filters") {
                budget = .any
                selectedGenres = []
            }
            .disabled(budget == .any && selectedGenres.isEmpty)
        }
    }
}
