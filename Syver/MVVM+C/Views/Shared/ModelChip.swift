//
//  ModelChip.swift
//  Syver
//
//  Created by Wiktor Drab on 24/11/2025.
//

import SwiftUI

struct ModelChip: View {
    let model: AIModel
    let isFree: Bool
    let isDark: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: { UIImpactFeedbackGenerator(style: .soft).impactOccurred(); action() }) {
            HStack(spacing: 8) {
                Image(systemName: "atom")
                Text(model.name)
                    .font(.subheadline)
                    .foregroundColor(isDark ? .white : .black)
                    .bold()
                if isFree {
                    Text("FREE")
                        .font(.caption2.weight(.heavy))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.green.opacity(0.15))
                        .foregroundColor(.green)
                        .cornerRadius(6)
                        .padding(.leading, 2)
                }
            }
            .padding(.vertical, 4)
            .padding()
            .background(glassBackground)
        }
        .buttonStyle(.plain)
    }
    
    private var glassBackground: some View {
        ZStack {
            // base frosted layer
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(isDark ? Color.white.opacity(0.06) : Color.white.opacity(0.6))
            
            // existing glossy highlight
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(isDark ? 0.05 : 0.4),
                            Color.clear
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .blendMode(.overlay)
            
            // green accent if free
            if isFree {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(stops: [
                                .init(color: Color.green.opacity(0.55), location: 0.0),
                                .init(color: Color.green.opacity(0.25), location: 0.25),
                                .init(color: Color.green.opacity(0.08), location: 0.55),
                                .init(color: Color.clear, location: 1.0)
                            ]),
                            startPoint: .topTrailing,
                            endPoint: .bottomLeading
                        )
                    )
                    .blendMode(.overlay)
            }
        }
    }
}
