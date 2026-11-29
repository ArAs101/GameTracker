//
//  RootTabView.swift
//  GameTracker
//
//  Created by Armin Assadzadeh on 29.11.26.
//

import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            ContentView()
                .tabItem {
                    Label("My Games", systemImage: "gamecontroller")
                }

            PickGameView()
                .tabItem {
                    Label("Pick", systemImage: "dice")
                }
        }
    }
}
