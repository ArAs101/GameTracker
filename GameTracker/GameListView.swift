//
//  ContentView.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 22.11.26.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TrackedGame.title)
    private var games: [TrackedGame]

    @State private var showingAddGame = false
    @State private var gameToDelete: TrackedGame?
    @State private var deleteError: String?
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(games) { game in
                    gameRow(game)
                }
            }
            .listStyle(.plain)
            .overlay {
                if games.isEmpty {
                    ContentUnavailableView(
                        "No tracked games",
                        systemImage: "gamecontroller",
                        description: Text(
                            "Add your first game to your collection."
                        )
                    )
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                RAWGAttributionFooter()
            }
            .navigationTitle("My Tracked Games")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddGame = true
                    } label: {
                        Label("Add Game", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddGame) {
                GameSearchView()
            }
            .confirmGameDeletion(for: $gameToDelete) { game in
                deleteGame(game)
            }
            .errorAlert("Delete failed", message: $deleteError)
        }
    }

    private func gameRow(_ game: TrackedGame) -> some View {
        NavigationLink {
            GameDetailView(game: game)
        } label: {
            GameRowCard(game: game, size: .compact, detail: .rating)
        }
        .buttonStyle(.plain)
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
        .listRowInsets(
            EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16)
        )
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            deleteButton(for: game)
        }
    }

    private func deleteButton(for game: TrackedGame) -> some View {
        Button {
            gameToDelete = game
        } label: {
            Label("Delete", systemImage: "trash")
        }
        .tint(.red)
    }
    
    private func deleteGame(_ game: TrackedGame) {
        withAnimation {
            do {
                try modelContext.deleteAndSave(game)
            } catch {
                deleteError = error.localizedDescription
            }
        }
    }
}
