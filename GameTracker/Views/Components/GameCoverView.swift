//
//  GameCoverView.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 30.11.26.
//


import SwiftUI

// Cover image of a game, with a placeholder while loading or if missing
struct GameCoverView: View {
    let url: URL?
    let width: CGFloat
    let height: CGFloat
    var cornerRadius: CGFloat = 0

    var body: some View {
        AsyncImage(url: url) { image in
            image
                .resizable()
                .scaledToFill()
        } placeholder: {
            Image(systemName: "gamecontroller.fill")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
        }
        .frame(width: width, height: height)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
    }
}
