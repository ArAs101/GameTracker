//
//  RAWGRequestLog.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 30.11.26.
//


import Foundation

// Counts the RAWG requests sent from this device per calendar month. RAWG shows no usage numbers, so this is the only way to see what the app spends
enum RAWGRequestLog {
    private static var key: String {
        let parts = Calendar.current.dateComponents([.year, .month], from: .now)
        return "rawg.requests.\(parts.year ?? 0)-\(parts.month ?? 0)"
    }

    // Requests sent from this device in the current month
    static var countThisMonth: Int {
        UserDefaults.standard.integer(forKey: key)
    }

    // Call right before a request is sent
    static func record(path: String) {
        let count = countThisMonth + 1
        UserDefaults.standard.set(count, forKey: key)

        #if DEBUG
        print("RAWG request #\(count) this month: /\(path)")
        #endif
    }
}
