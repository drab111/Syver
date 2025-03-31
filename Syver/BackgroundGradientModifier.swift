//
//  BackgroundGradientModifier.swift
//  Syver
//
//  Created by Wiktor Drab on 31/03/2025.
//

import SwiftUI

struct BackgroundGradient: ViewModifier {
    func body(content: Content) -> some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [.black, Color(white: 0.2)]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            content
        }
    }
}

extension View {
    func withGradientBackground() -> some View {
        self.modifier(BackgroundGradient())
    }
}
