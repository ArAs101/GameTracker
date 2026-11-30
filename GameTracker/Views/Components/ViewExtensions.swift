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
    
    // Standard error alert, shown as long as "message" is not nil
    func errorAlert(_ title: String, message: Binding<String?>) -> some View {
        alert(
            title,
            isPresented: Binding<Bool>(
                get: { message.wrappedValue != nil },
                set: { (isShown: Bool) in
                    if !isShown { message.wrappedValue = nil }
                }
            ),
            presenting: message.wrappedValue
        ) { _ in
            Button("OK", role: .cancel) {}
        } message: { text in
            Text(text)
        }
    }}
