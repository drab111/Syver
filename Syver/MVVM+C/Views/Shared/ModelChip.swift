//
//  ModelChip.swift
//  Syver
//
//  Created by Wiktor Drab on 24/11/2025.
//

import SwiftUI

struct ModelChip: View {
    let modelName: String
    let isDark: Bool
    let action: () -> Void

    var body: some View {
        Button(action: { UIImpactFeedbackGenerator(style: .soft).impactOccurred(); action() }) {
            HStack(spacing: 8) {
                Image(systemName: "atom")
                Text(modelName)
                    .font(.subheadline)
                    .foregroundColor(isDark ? .white : .black)
                    .bold()
            }
            .padding(.vertical, 4)
            .padding()
            .background {
                if isDark {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(.ultraThinMaterial)
                } else {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color.black.opacity(0.06))
                }
            }
        }
        .buttonStyle(.plain)
    }
}
