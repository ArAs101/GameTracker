//
//  GameStatus.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 30.11.26.
//


import Foundation

enum GameStatus: String, CaseIterable {
    case planned = "Planned"
    case playing = "Playing"
    case paused = "Paused"
    case completed = "Completed"
    case dropped = "Dropped"
}