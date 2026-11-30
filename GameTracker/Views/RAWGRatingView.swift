//
//  RAWGRatingView.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 29.11.26.
//

import SwiftUI

struct RAWGRatingView: View {
    let rawgID: Int

    private enum LoadState {
        case loading
        case loaded(RAWGGameDetail)
        case failed
    }

    @State private var state: LoadState = .loading
    @State private var loadedID: Int?

    private let rawgService = RAWGService()

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Community rating")
                    .font(.headline)
                
                Spacer()
                
                content
            }
            if case .loaded(let detail) = state, detail.hasBreakdown {
                RatingBreakdownView(buckets: detail.ratingBreakdown)
            }
        }
        .task(id: rawgID) {
            guard loadedID != rawgID else { return }
            await load()
        }
    }

    @ViewBuilder
    private var content: some View {
        switch state {
        case .loading:
            ProgressView()

        case .loaded(let detail):
            if let rating = detail.rating,
               let count = detail.totalRatings,
               count > 0 {
                ratingSummary(rating: rating, count: count)
            } else {
                Text("No ratings yet")
                    .foregroundStyle(.secondary)
            }

        case .failed:
            HStack(spacing: 8) {
                Text("Unavailable")
                    .foregroundStyle(.secondary)

                Button("Retry") {
                    Task { await load() }
                }
                .buttonStyle(.borderless)
            }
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

    private func load() async {
        state = .loading

        do {
            let detail = try await rawgService.fetchGameDetail(id: rawgID)
            state = .loaded(detail)
            loadedID = rawgID
        } catch {
            // The Task will be cancelled when leaving the view and not cause an error
            guard !Task.isCancelled else { return }
            state = .failed
        }
    }
}
