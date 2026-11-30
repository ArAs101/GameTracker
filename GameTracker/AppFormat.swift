//
//  AppFormat.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 29.11.26.
//

import Foundation

enum AppFormat {
    private static let locale = Locale(identifier: "en_US")

    static func integer(_ value: Int) -> String {
        value.formatted(.number.locale(locale))
    }

    static func decimal(_ value: Double, fractionDigits: Int = 1) -> String {
        value.formatted(
            .number
                .precision(.fractionLength(fractionDigits))
                .locale(locale)
        )
    }
    
    // "2022-02-25" -> "2022"; no date -> "Unknown year"
    static func releaseYear(from date: String?) -> String {
        guard let date else {
            return "Unknown year"
        }

        return String(date.prefix(4))
    }
    
    // e.g., "2 hours ago" or "now"
    static func relativeDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = locale
        formatter.unitsStyle = .full
        formatter.dateTimeStyle = .named

        return formatter.localizedString(for: date, relativeTo: .now)
    }
    
    static func percent(_ fraction: Double) -> String {
        fraction.formatted(
            .percent
                .precision(.fractionLength(0))
                .locale(locale)
        )
    }
}
