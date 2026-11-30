//
//  GameDeletionConfirmation.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 30.11.26.
//

import SwiftUI
import SwiftData

// Uniform confirmation dialog for deleting a game. // The calling View determines what happens after confirmation
private struct GameDeletionConfirmation: ViewModifier {
    @Binding var game: TrackedGame?
    let onConfirm: (TrackedGame) -> Void

    func body(content: Content) -> some View {
        content.alert(
            "Delete game?",
            isPresented: Binding<Bool>(
                get: { game != nil },
                set: { (isShown: Bool) in
                    if !isShown { game = nil }
                }
            ),
            presenting: game
        ) { game in
            Button("Cancel", role: .cancel) {}

            Button("Delete", role: .destructive) {
                onConfirm(game)
            }
        } message: { game in
            Text(
                "Are you sure you want to delete \(game.title) and all associated data? This action cannot be undone."
            )
        }
    }
}

extension View {
    func confirmGameDeletion(
        for game: Binding<TrackedGame?>,
        onConfirm: @escaping (TrackedGame) -> Void
    ) -> some View {
        modifier(GameDeletionConfirmation(game: game, onConfirm: onConfirm))
    }
}

extension ModelContext {
    func deleteAndSave(_ game: TrackedGame) throws {
        delete(game)

        do {
            try save()
        } catch {
            rollback()
            throw error
        }
    }
}
