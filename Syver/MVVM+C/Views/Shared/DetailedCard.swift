//
//  DetailedCard.swift
//  Syver
//
//  Created by Wiktor Drab on 23/11/2025.
//

import SwiftUI

struct DetailCard: View {
    let title: String
    let subtitle: String
    let system: String
    let isDark: Bool
    let destination: URL?
    let action: (() -> Void)?

    var body: some View {
        Group {
            if let destination {
                Link(destination: destination) { cardContent }
            } else if let action {
                Button(action: { UIImpactFeedbackGenerator(style: .soft).impactOccurred(); action() }) { cardContent }
            }
        }
        .buttonStyle(.plain)
    }
    
    private var cardContent: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: system)
                .font(.title2)
                .frame(width: 44, height: 44)
                .background(RoundedRectangle(cornerRadius: 12).fill(isDark ? Color.white.opacity(0.03) : Color.white.opacity(0.15)))
                .foregroundColor(isDark ? Color(white: 0.7) : Color(white: 0.35))
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .bold()
                    .foregroundColor(isDark ? .white : .black)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(isDark ? .gray : Color(white: 0.3))
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(isDark ? .gray : Color(white: 0.3))
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 12)
            .fill(isDark ? Color.black.opacity(0.2) : Color.black.opacity(0.06)))
    }
}
