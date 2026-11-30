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

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                // Game information
                HStack(alignment: .top, spacing: 16) {
                    AsyncImage(
                        url: game.coverURL.flatMap {
                            URL(string: $0)
                        }
                    ) { image in
                        image
                            .resizable()
                            .scaledToFill()
                    } placeholder: {
                        Image(systemName: "gamecontroller.fill")
                            .foregroundStyle(.secondary)
                    }
                    .frame(width: 110, height: 145)
                    .clipped()
                    .clipShape(
                        RoundedRectangle(cornerRadius: 10)
                    )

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

                    Text(
                        game.status.isEmpty
                            ? "-"
                            : game.status
                    )
                }

                // Rating
                HStack {
                    Text("My rating")
                        .font(.headline)

                    Spacer()

                    if game.rating == 0 {
                        Text("Not rated")
                            .foregroundStyle(.secondary)
                    } else {
                        HStack(spacing: 4) {
                            ForEach(1...5, id: \.self) { star in
                                Image(
                                    systemName: star <= game.rating
                                        ? "star.fill"
                                        : "star"
                                )
                                .foregroundStyle(.orange)
                            }
                        }
                    }
                }
                
                RAWGRatingView(rawgID: game.rawgID)
            }
            .padding()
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
}
