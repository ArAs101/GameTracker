//
//  ViewExtensions.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 30.11.26.
//

import SwiftUI

extension View {
    // Light gray rounded card background with inner padding
    func cardStyle() -> some View {
        padding(12)
            .background(
                Color.gray.opacity(0.08),
                in: RoundedRectangle(cornerRadius: 12)
            )
    }
}
