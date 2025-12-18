//
//  PricingRow.swift
//  Syver
//
//  Created by Wiktor Drab on 30/11/2025.
//

import SwiftUI

struct PricingRow: View {
    let title: String
    let value: String
    let isLast: Bool
    let isDark: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(cleanTitle(title))
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(isDark ? .white : .black)
                
                Spacer()
                
                Text(value)
                    .font(.system(.callout, design: .monospaced))
                    .foregroundColor(isDark ? Color(white: 0.7) : Color(white: 0.35))
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 16)
            
            if !isLast {
                Divider()
                    .background(isDark ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
                    .padding(.leading, 16)
            }
        }
        .background(isDark ? Color.black.opacity(0.2) : Color.clear)
    }
    
    private func cleanTitle(_ text: String) -> String {
        return text.replacingOccurrences(of: "_", with: " ").capitalized
    }
}
