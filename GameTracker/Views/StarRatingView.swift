//
//  StarRatingView.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 30.11.26.
//


import SwiftUI

// Read-only display of a 1-5 star rating
struct StarRatingView: View {
    let rating: Int
    var font: Font = .body

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...5, id: \.self) { star in
                Image(systemName: star <= rating ? "star.fill" : "star")
                    .foregroundStyle(.orange)
                    .font(font)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(rating) out of 5 stars")
    }
}
