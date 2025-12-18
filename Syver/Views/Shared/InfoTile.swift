//
//  InfoTile.swift
//  Syver
//
//  Created by Wiktor Drab on 24/11/2025.
//

import SwiftUI

struct InfoTile: View {
    let title: String
    let subtitle: String?
    let isDark: Bool
    var action: (() -> Void)? = nil
    
    var body: some View {
        Button(action: { UIImpactFeedbackGenerator(style: .soft).impactOccurred(); action?() }) {
            HStack(spacing: 12) {
                Spacer()
                
                VStack(alignment: .center, spacing: 4) {
                    Text(title)
                        .font(.subheadline)
                        .bold()
                        .foregroundColor(isDark ? .white : .black)
                    
                    if let subtitle = subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundColor(isDark ? Color(white: 0.75) : Color(white: 0.35))
                            .lineLimit(2)
                    }
                }
                .multilineTextAlignment(.center)
                
                Spacer()
            }
            .frame(height: 60)
            .padding(12)
            .background(backgroundStyle)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(0.03), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(isDark ? 0.5 : 0.1), radius: 18, x: 0, y: 10)
        }
        .buttonStyle(.plain)
    }
    
    private var backgroundStyle: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [(isDark ? Color.white.opacity(0.04) : Color.white.opacity(0.5)), Color.clear]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .blendMode(.overlay)
            
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(gradient: Gradient(stops: [
                        .init(color: accentColor.opacity(0.05), location: 0.0),
                        .init(color: accentColor.opacity(0.03), location: 0.3),
                        .init(color: Color.clear, location: 0.5)
                    ]), startPoint: .trailing, endPoint: .leading)
                )
                .mask(RoundedRectangle(cornerRadius: 18))
                .allowsHitTesting(false)
            
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: accentColor.opacity(0.05), location: 0.0),
                            .init(color: accentColor.opacity(0.03), location: 0.3),
                            .init(color: .clear, location: 0.5)
                        ]), startPoint: .leading, endPoint: .trailing
                    )
                )
                .mask(RoundedRectangle(cornerRadius: 18))
                .allowsHitTesting(false)
            
            // Subtle glossy highlight
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(LinearGradient(colors: [Color.white.opacity(isDark ? 0.02 : 0.06), Color.clear], startPoint: .top, endPoint: .center))
                .blendMode(.overlay)
                .allowsHitTesting(false)
        }
    }
    
    private var accentColor: Color {
        isDark ? Color(red: 0.40, green: 0.65, blue: 0.95) : Color(red: 0.08, green: 0.56, blue: 0.95)
    }
}
