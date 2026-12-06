//
//  RatingBreakdownView.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 29.11.26.
//

import SwiftUI

struct RatingBreakdownView: View {
    let buckets: [RAWGRatingBucket]
    
    private var total: Int {
        max(buckets.reduce(0) { $0 + $1.count }, 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            bar

            ForEach(buckets) { bucket in
                legendRow(bucket)
            }
        }
    }

    private var bar: some View {
        GeometryReader { proxy in
            HStack(spacing: 0) {
                ForEach(buckets) { bucket in
                    Rectangle()
                        .fill(color(for: bucket))
                        .frame(
                            width: proxy.size.width
                                * CGFloat(bucket.count) / CGFloat(total)
                        )
                }
            }
        }
        .frame(height: 12)
        .clipShape(Capsule())
        .accessibilityHidden(true)
    }

    private func legendRow(_ bucket: RAWGRatingBucket) -> some View {
        let name = bucket.title.capitalized
        let noun = bucket.count == 1 ? "rating" : "ratings"
        let countText = "\(AppFormat.integer(bucket.count)) \(noun)"
        let shareText = AppFormat.percent(Double(bucket.count) / Double(total))

        return HStack(spacing: 8) {
            Circle()
                .fill(color(for: bucket))
                .frame(width: 10, height: 10)

            Text(name)

            Spacer()

            Text(countText)
                .foregroundStyle(.secondary)

            Text("(\(shareText) share)")
                .foregroundStyle(.secondary)
                .frame(minWidth: 44, alignment: .trailing)
        }
        .font(.subheadline)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(name): \(countText), \(shareText)")
    }

    private func color(for bucket: RAWGRatingBucket) -> Color {
        switch bucket.title.lowercased() {
        case "exceptional": .green
        case "recommended": .blue
        case "meh": .orange
        case "skip": .red
        default: .gray
        }
    }
}
