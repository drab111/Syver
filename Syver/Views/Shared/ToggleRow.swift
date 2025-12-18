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
    let sliderValue: Binding<Double>?
    let isDark: Bool
    
    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 14) {
                // Icon box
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
                
                // Texts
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
                
                // Switch
                Toggle("", isOn: $isOn)
                    .labelsHidden()
                    .toggleStyle(SwitchToggleStyle(tint: Color(red: 0.40, green: 0.65, blue: 0.95)))
                    .onChange(of: isOn) { UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
            }
            .padding(14)
            .zIndex(1) // to ensure the header is positioned above the expanding slider while it animates
            
            // Conditional slider area
            if let slider = sliderValue, isOn {
                VStack(spacing: 8) {
                    HStack {
                        Text("Scroll speed")
                            .font(.footnote)
                            .fontWeight(.semibold)
                            .foregroundColor(isDark ? .white : .black)
                        
                        Spacer()
                        
                        // Current speed label
                        Text(String(format: "%.1fx", slider.wrappedValue))
                            .font(.caption)
                            .foregroundColor(isDark ? Color(white: 0.8) : Color(white: 0.3))
                            .padding(.trailing, 6)
                    }
                    .padding(.horizontal, 8)
                    
                    Slider(value: slider, in: 0.1...1.0, step: 0.1, onEditingChanged: { editing in
                        if !editing { UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
                    })
                    .tint(Color(red: 0.40, green: 0.65, blue: 0.95))
                    .padding(.horizontal, 6)
                }
                .padding(.top, 2)
                .padding(.bottom, 12)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .background(backgroundStyle)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .animation(.spring(response: 0.4, dampingFraction: 0.75, blendDuration: 0), value: isOn)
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
            
            // Subtle contour
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.white.opacity(isDark ? 0.05 : 0.2), lineWidth: 1)
        }
    }
}
