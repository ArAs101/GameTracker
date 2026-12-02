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
    @State private var refreshError: String?
    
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
                
                RAWGRatingView(
                    game: game,
                    loadFailed: syncFailed,
                    onRetry: { Task { await refreshMetadata(force: true) } }
                )
                
                if let fetchedAt = game.metadataFetchedAt {
                    Text("RAWG data updated \(AppFormat.relativeDate(fetchedAt))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding()
        }
        .task(id: game.rawgID) {
            await refreshMetadata()
        }
        .refreshable {
            await refreshMetadata(force: true)
        }
        .errorAlert("Refresh failed", message: $refreshError)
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
            // Delete the game only now so no View will show it afterwards
            if deletionRequested {
                try? modelContext.deleteAndSave(game)
            }
        }
    }
    
    // Loads the RAWG data if it is missing or older than two weeks. "force" ignores that and always loads
    private func refreshMetadata(force: Bool = false) async {
        guard force || game.needsMetadataRefresh else { return }
        
        syncFailed = false
        
        do {
            try await GameMetadataSync().refresh(game, in: modelContext)
        } catch {
            // A cancelled task (e.g., leaving the screen) is not a failure
            guard !Task.isCancelled else { return }
            
            syncFailed = true
            
            // A manual refresh needs visible feedback, a background one does not
            if force {
                refreshError = error.localizedDescription
            }
        }
    }
}
