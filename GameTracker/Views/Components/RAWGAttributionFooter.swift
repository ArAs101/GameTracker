//
//  RAWGAttributionFooter.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 30.11.26.
//


import SwiftUI

// RAWG attribution footer above the Tab bar at the bottom of a View
struct RAWGAttributionFooter: View {
    var body: some View {
        Link(
            "Game data provided by RAWG",
            destination: URL(string: "https://rawg.io")!
        )
        .font(.caption)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(.regularMaterial)
    }
}
