//
//  CoverImageCache.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 30.11.26.
//


import SwiftUI

// Keeps decoded cover images in memory, so scrolling and navigating do not reload them
@MainActor
final class CoverImageCache {
    static let shared = CoverImageCache()

    private let cache = NSCache<NSURL, UIImage>()

    // Loads that are currently running, so the same URL is only requested once
    private var runningLoads: [URL: Task<UIImage?, Never>] = [:]

    private init() {
        // The system drops the images on memory pressure
        cache.countLimit = 150
    }

    // Image that is already in memory. Returns nil without loading anything
    func cachedImage(for url: URL) -> UIImage? {
        cache.object(forKey: url as NSURL)
    }

    // Image from memory, from the URL cache on disk or from the network
    func image(for url: URL) async -> UIImage? {
        if let image = cachedImage(for: url) { return image }

        if let running = runningLoads[url] {
            return await running.value
        }

        let load = Task<UIImage?, Never> {
            do {
                let (data, _) = try await URLSession.shared.data(from: url)
                return UIImage(data: data)
            } catch {
                return nil
            }
        }

        runningLoads[url] = load
        let image = await load.value
        runningLoads[url] = nil

        // A failed load is not stored, so the next view can try again
        if let image {
            cache.setObject(image, forKey: url as NSURL)
        }

        return image
    }
}
