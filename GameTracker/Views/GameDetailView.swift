//
//  GameDetailView.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 22.11.26.
//

import SwiftUI
import SwiftData

struct GameDetailView: View {
    let game: TrackedGame

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @State private var showingEdit = false
    @State private var deletionRequested = false
    
    // true if loading the RAWG data failed
    @State private var syncFailed = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                // Game information
                HStack(alignment: .top, spacing: 16) {
                    GameCoverView(url: game.coverImageURL, width: 110, height: 145, cornerRadius: 10)

                    VStack(alignment: .leading, spacing: 8) {
                        Text(game.title)
                            .font(.title3)
                            .bold()

                        Text(game.releaseYear)
                            .foregroundStyle(.secondary)
                    }
                }

                // Status
                HStack {
                    Text("Status")
                        .font(.headline)

                    Spacer()

                    Text(game.displayStatus)
                }

                Divider()
                
                // Rating
                HStack {
                    Text("My rating")
                        .font(.headline)

                    Spacer()

                    if game.rating == 0 {
                        Text("Not rated")
                            .foregroundStyle(.secondary)
                    } else {
                        StarRatingView(rating: game.rating)
                    }
                }
                
                Divider()
                
                GameMetadataView(game: game, loadFailed: syncFailed)
                
                Divider()
                
                RAWGRatingView(game: game, loadFailed: syncFailed, onRetry: { Task { await syncIfNeeded() } }
                )
            }
            .padding()
        }
        .task(id: game.rawgID) {
            await syncIfNeeded()
        }
        .navigationTitle("Game details")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            RAWGAttributionFooter()
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showingEdit = true
                } label: {
                    Image(systemName: "square.and.pencil")
                }
                .accessibilityLabel("Edit game")
            }
        }
        .sheet(isPresented: $showingEdit, onDismiss: {
            // Sheet is gone -> leave detail View
            if deletionRequested {
                dismiss()
            }
        }) {
            NavigationStack {
                GameEditView(game: game) {
                    deletionRequested = true
                }
            }
        }
        .onDisappear {
            // Delete the game only now so o View will show it afterwards
            if deletionRequested {
                try? modelContext.deleteAndSave(game)
            }
        }
    }
    
    // Loads the RAWG data once, afterwards only if it is missing or older than two weeks
    private func syncIfNeeded() async {
        guard game.needsMetadataRefresh else { return }

        syncFailed = false

        do {
            try await GameMetadataSync().refresh(game, in: modelContext)
        } catch {
            // A cancelled task (e.g., leaving the screen) is not considered a failure
            if !Task.isCancelled {
                syncFailed = true
            }
        }
    }}
