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
    let cornerRadius: CGFloat

    @State private var image: UIImage?

    init(url: URL?, width: CGFloat, height: CGFloat, cornerRadius: CGFloat = 0) {
        self.url = url
        self.width = width
        self.height = height
        self.cornerRadius = cornerRadius

        // Start with the image from memory, so a known cover appears without a placeholder
        _image = State(
            initialValue: url.flatMap { CoverImageCache.shared.cachedImage(for: $0) }
        )
    }

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                placeholder
            }
        }
        .frame(width: width, height: height)
        .clipped()
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
        .task(id: url) {
            await loadImage()
        }
    }

    private var placeholder: some View {
        ZStack {
            Color.gray.opacity(0.12)

            Image(systemName: "gamecontroller.fill")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
        }
    }

    private func loadImage() async {
        guard let url else {
            image = nil
            return
        }

        if let cached = CoverImageCache.shared.cachedImage(for: url) {
            image = cached
            return
        }

        image = await CoverImageCache.shared.image(for: url)
    }
}
