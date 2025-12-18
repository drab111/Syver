//
//  HubBanner.swift
//  Syver
//
//  Created by Wiktor Drab on 28/11/2025.
//

import SwiftUI

struct HubBanner: View {
    let isDark: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: { UIImpactFeedbackGenerator(style: .soft).impactOccurred(); action() }) {
            HStack(spacing: 16) {
                Image(isDark ? "SyverLogoWhite" : "SyverLogoBlack")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 52, height: 52)
                    .padding(6)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("Help Center")
                        .font(.headline)
                        .bold()
                        .foregroundColor(isDark ? .white : .black)
                    
                    Text("FAQ, Documentation & More")
                        .font(.caption)
                        .foregroundColor(isDark ? .gray : Color(white: 0.3))
                }
                
                Spacer(minLength: 8)
                
                Image(systemName: "chevron.right")
                    .foregroundColor(isDark ? .gray : Color(white: 0.3))
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 14)
            .frame(minHeight: 65)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(isDark ? Color.black.opacity(0.20) : Color.black.opacity(0.06))
            )
            .shadow(color: Color.black.opacity(isDark ? 0.28 : 0.04), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
}
