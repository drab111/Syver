//
//  OptionButton.swift
//  Syver
//
//  Created by Wiktor Drab on 27/11/2025.
//

import SwiftUI

struct OptionButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let isDark: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: { UIImpactFeedbackGenerator(style: .medium).impactOccurred(); action() }) {
            VStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.title2)
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }
            .foregroundColor(contentColor)
            .frame(maxWidth: .infinity)
            .frame(height: 85)
            .background {
                if isSelected {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(isDark ? Color.white.opacity(0.15) : Color.black.opacity(0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: 18)
                                .stroke(isDark ? .white.opacity(0.3) : .black.opacity(0.3), lineWidth: 1)
                        )
                } else {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.03))
                }
            }
            .animation(.easeInOut(duration: 0.2), value: isSelected)
        }
        .buttonStyle(.plain)
    }
    
    private var contentColor: Color {
        if isSelected {
            return isDark ? .white : .black
        } else { return .gray }
    }
}
