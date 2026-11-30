//
//  RAWGRatingView.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 29.11.26.
//

import SwiftUI

// Community rating from RAWG, read from the local copy of the data
struct RAWGRatingView: View {
    let game: TrackedGame

    // true if loading failed and there is nothing stored to show
    let loadFailed: Bool
    let onRetry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Community rating")
                    .font(.headline)

                Spacer()

                content
            }

            if !breakdown.isEmpty {
                RatingBreakdownView(buckets: breakdown)
            }
        }
    }

    // Only show the breakdown if at least one category has ratings
    private var breakdown: [RAWGRatingBucket] {
        let buckets = game.ratingBreakdown ?? []
        return buckets.contains { $0.count > 0 } ? buckets : []
    }

    @ViewBuilder
    private var content: some View {
        if let count = game.communityRatingsCount {
            if let rating = game.communityRating, count > 0 {
                ratingSummary(rating: rating, count: count)
            } else {
                Text("No ratings yet")
                    .foregroundStyle(.secondary)
            }
        } else if loadFailed {
            HStack(spacing: 8) {
                Text("Unavailable")
                    .foregroundStyle(.secondary)

                Button("Retry", action: onRetry)
                    .buttonStyle(.borderless)
            }
        } else {
            ProgressView()
        }
    }

    private func ratingSummary(rating: Double, count: Int) -> some View {
        let average = AppFormat.decimal(rating)
        let countText = AppFormat.integer(count)
        let noun = count == 1 ? "rating" : "ratings"

        return VStack(alignment: .trailing, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .foregroundStyle(.orange)

                Text("\(average) / 5")
                    .bold()
            }

            Text("\(countText) \(noun)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            "Community rating: \(average) out of 5, based on \(countText) \(noun)"
        )
    }
}
