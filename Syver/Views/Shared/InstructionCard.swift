//
//  InstructionCard.swift
//  Syver
//
//  Created by Wiktor Drab on 28/11/2025.
//

import SwiftUI

struct InstructionCard: View {
    let title: String
    let description: String
    let isDark: Bool
    let height: CGFloat
    
    var body: some View {
        VStack(alignment: .center, spacing: 10) {
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(isDark ? .white : .black)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
            
            Text(description)
                .font(.subheadline)
                .foregroundColor(isDark ? Color(white: 0.7) : Color(white: 0.35))
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 12)
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .background(backgroundStyle)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
    
    private var backgroundStyle: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [(isDark ? Color.white.opacity(0.035) : Color.white.opacity(0.2)), Color.clear]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .blendMode(.overlay)
            
            // Faint color accent strip (diagonal)
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(gradient: Gradient(stops: [
                        .init(color: accentColor.opacity(0.12), location: 0.0),
                        .init(color: accentColor.opacity(0.04), location: 0.3),
                        .init(color: Color.clear, location: 0.85)
                    ]), startPoint: .topTrailing, endPoint: .bottomLeading)
                )
                .mask(RoundedRectangle(cornerRadius: 18))
                .allowsHitTesting(false)
            
            // Subtle glossy highlight
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(colors: [Color.white.opacity(isDark ? 0.02 : 0.06), Color.clear], startPoint: .top, endPoint: .center)
                )
                .blendMode(.overlay)
                .allowsHitTesting(false)
        }
    }
    
    private var accentColor: Color {
        isDark ? Color(red: 0.40, green: 0.65, blue: 0.95) : Color(red: 0.08, green: 0.56, blue: 0.95)
    }
}

