//
//  TutorialStepRow.swift
//  Syver
//
//  Created by Wiktor Drab on 03/12/2025.
//

import SwiftUI

struct TutorialStepRow: View {
    let stepNumber: String
    let title: String
    let description: String
    let icon: String
    let buttonTitle: String
    let isDark: Bool
    let action: () -> Void
    
    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            // step number indicator
            Text(stepNumber)
                .font(.caption)
                .fontWeight(.black)
                .foregroundColor(isDark ? .black : .white)
                .frame(width: 24, height: 24)
                .background(Circle().fill(isDark ? .gray : Color(white: 0.3)))
                .padding(.top, 2)
            
            VStack(alignment: .leading, spacing: 8) {
                // content
                HStack {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(isDark ? .white : .black)
                    Spacer()
                }
                
                Text(description)
                    .font(.subheadline)
                    .foregroundColor(isDark ? Color(white: 0.7) : Color(white: 0.35))
                    .fixedSize(horizontal: false, vertical: true)
                    .lineLimit(3)
                
                // action button
                HStack {
                    Spacer()
                    Button(action: { UIImpactFeedbackGenerator(style: .soft).impactOccurred(); action() }) {
                        HStack(spacing: 6) {
                            Text(buttonTitle)
                                .font(.caption)
                                .fontWeight(.semibold)
                            Image(systemName: "chevron.right")
                                .font(.caption2)
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 14)
                        .background(innerButtonStyle)
                        .foregroundColor(isDark ? .white : .black)
                    }
                }
                .padding(.top, 4)
            }
        }
        .padding(16)
        .background(backgroundStyle)
    }
    
    private var innerButtonStyle: some View {
        ZStack {
            Capsule()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [(isDark ? Color.white.opacity(0.3) : Color.white.opacity(0.4)), Color.clear]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .blendMode(.overlay)
        }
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
            
            // faint color accent strip (diagonal)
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
            
            // subtle glossy highlight
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(colors: [Color.white.opacity(isDark ? 0.02 : 0.06), Color.clear], startPoint: .top, endPoint: .center)
                )
                .blendMode(.overlay)
                .allowsHitTesting(false)
        }
    }
    
    // Computed accent color
    private var accentColor: Color {
        isDark ? Color(red: 0.40, green: 0.65, blue: 0.95) : Color(red: 0.08, green: 0.56, blue: 0.95)
    }
}
