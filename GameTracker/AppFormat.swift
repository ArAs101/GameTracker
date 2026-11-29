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
    
    static func percent(_ fraction: Double) -> String {
        fraction.formatted(
            .percent
                .precision(.fractionLength(0))
                .locale(locale)
        )
    }
}
