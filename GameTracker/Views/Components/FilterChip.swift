//
//  FilterChip.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 30.11.26.
//


import SwiftUI

// Toggleable pill-shaped chip, e.g. for filter options
struct FilterChip: View {
    let title: String
    let isSelected: Bool

    // false if selecting this chip would not produce any results
    var isAvailable: Bool = true

    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .foregroundStyle(isSelected ? Color.white : Color.primary)
                .background(
                    isSelected ? Color.accentColor : Color.gray.opacity(0.15),
                    in: Capsule()
                )
        }
        .buttonStyle(.plain)
        // Dimmed, but still tappable, so a selected chip can always be removed
        .opacity(isAvailable || isSelected ? 1 : 0.4)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint(isAvailable ? Text("") : Text("No matching games"))
    }
}
