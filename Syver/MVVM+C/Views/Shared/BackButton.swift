//
//  BackButton.swift
//  Syver
//
//  Created by Wiktor Drab on 27/11/2025.
//

import SwiftUI

struct BackButton: View {
    let isDark: Bool
    let action: () -> Void
    
    var body: some View {
        Button( action: {UIImpactFeedbackGenerator(style: .soft).impactOccurred(); action() } ) {
            Image(systemName: "chevron.left")
                .font(.title3.bold())
                .foregroundColor(isDark ? .white : .black)
                .frame(width: 44, height: 44)
                .background(materialBackground)
        }
    }
    
    @ViewBuilder
    private var materialBackground: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(isDark ? .ultraThinMaterial : .ultraThickMaterial)
    }
}
