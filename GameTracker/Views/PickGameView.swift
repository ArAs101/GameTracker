//
//  PickGameView.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 29.11.26.
//

import SwiftUI

struct PickGameView: View {
    var body: some View {
        NavigationStack {
            ContentUnavailableView(
                "Coming soon",
                systemImage: "dice",
                description: Text(
                    "Soon you can get a game picked from your backlog here."
                )
            )
            .navigationTitle("Pick a Game for me")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}
