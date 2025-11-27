//
//  ToggleRow.swift
//  Syver
//
//  Created by Wiktor Drab on 27/11/2025.
//

import SwiftUI

struct ToggleRow: View {
    let title: String
    let subtitle: String
    let icon: String
    @Binding var isOn: Bool
    let isDark: Bool
    
    var body: some View {
        HStack(spacing: 14) {
            // icon box
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .frame(width: 48, height: 48)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(Color.white.opacity(0.1), lineWidth: 0.5)
                    )
                
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(isOn ? (isDark ? .white : .black) : .gray)
            }
            
            // texts
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(isDark ? .white : .black)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(isDark ? Color(white: 0.6) : Color(white: 0.4))
            }
            
            Spacer()
            
            // switch
            Toggle("", isOn: $isOn)
                .labelsHidden()
                .toggleStyle(SwitchToggleStyle(tint: Color(red: 0.40, green: 0.65, blue: 0.95)))
                .onChange(of: isOn) { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
        }
        .padding(14)
        .background(backgroundStyle)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
    
    private var backgroundStyle: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [(isDark ? Color.white.opacity(0.04) : Color.white.opacity(0.4)), Color.clear]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .blendMode(.overlay)
            
            // subtle contour
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(isDark ? 0.05 : 0.2), lineWidth: 1)
        }
    }
}
