//
//  GameRowCard.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 02.12.26.
//


import SwiftUI

// Card showing a tracked game with its cover. Used in the game list and for the picked game
struct GameRowCard: View {
    // Cover and title size
    enum Size {
        case compact
        case prominent

        var coverWidth: CGFloat {
            switch self {
            case .compact: return 80
            case .prominent: return 110
            }
        }

        var coverHeight: CGFloat {
            switch self {
            case .compact: return 100
            case .prominent: return 145
            }
        }

        var coverCornerRadius: CGFloat {
            switch self {
            case .compact: return 0
            case .prominent: return 10
            }
        }

        var titleFont: Font {
            switch self {
            case .compact: return .headline
            case .prominent: return .title3
            }
        }
    }

    // The extra line below the status
    enum Detail {
        case rating
        case metadata
    }

    let game: TrackedGame
    let size: Size
    let detail: Detail

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            GameCoverView(
                url: game.coverImageURL,
                width: size.coverWidth,
                height: size.coverHeight,
                cornerRadius: size.coverCornerRadius
            )

            VStack(alignment: .leading, spacing: 6) {
                Text(game.title)
                    .font(size.titleFont)
                    .bold(size == .prominent)

                Text(game.releaseYear)
                    .foregroundStyle(.secondary)

                Text("Status: \(game.displayStatus)")
                    .font(.subheadline)

                detailLine
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            // Always take the full height of the text instead of cutting it off
            .fixedSize(horizontal: false, vertical: true)
        }
        .cardStyle()
    }

    @ViewBuilder
    private var detailLine: some View {
        switch detail {
        case .rating:
            if game.rating > 0 {
                StarRatingView(rating: game.rating, font: .subheadline)
            } else {
                Text("Not rated")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

        case .metadata:
            Text(metadataText)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    // e.g., "80 h on average · Action, RPG"
    private var metadataText: String {
        var parts: [String] = []

        if let hours = game.playtimeHours, hours > 0 {
            parts.append("\(AppFormat.integer(hours)) h on average")
        } else {
            parts.append("No average playtime reported on RAWG")
        }

        if let genres = game.genres, !genres.isEmpty {
            parts.append(genres.joined(separator: ", "))
        }

        return parts.joined(separator: " · ")
    }
}
