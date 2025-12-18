//
//  FeatureCard.swift
//  Syver
//
//  Created by Wiktor Drab on 23/11/2025.
//

import SwiftUI

struct FeatureCard: View {
    let title: String
    let subtitle: String
    let icon: String
    let isDark: Bool
    var fullWidth: Bool = false
    var action: (() -> Void)? = nil
    
    var body: some View {
        Button(action: { UIImpactFeedbackGenerator(style: .soft).impactOccurred(); action?() }) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .frame(width: 64, height: 64)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(Color.white.opacity(0.06), lineWidth: 0.5)
                        )
                        .shadow(color: Color.black.opacity(isDark ? 0.5 : 0.1), radius: 8, x: 0, y: 6)
                    
                    Image(systemName: icon)
                        .font(.system(size: 22, weight: .semibold))
                        .foregroundColor(isDark ? Color(white: 0.75) : Color.black)
                        .opacity(0.95)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(isDark ? .white : .black)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(isDark ? Color(white: 0.75) : Color(white: 0.35))
                        .lineLimit(20)
                }
                
                if fullWidth { Spacer() }
                
                VStack {
                    Image(systemName: "chevron.right")
                        .font(.callout)
                        .foregroundColor(isDark ? Color(white: 0.75) : Color(white: 0.35))
                        .padding(8)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.03)))
                }
            }
            .padding(16)
            .background(backgroundStyle)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.03), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(isDark ? 0.5 : 0.1), radius: 18, x: 0, y: 10)
        }
        .buttonStyle(.plain)
        .frame(minWidth: fullWidth ? 0 : 240, maxWidth: .infinity, minHeight: 110)
    }
    
    // Moved out of the view builder: computed background style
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
    
    // Computed accent color
    private var accentColor: Color {
        isDark ? Color(red: 0.40, green: 0.65, blue: 0.95) : Color(red: 0.08, green: 0.56, blue: 0.95)
    }
}
