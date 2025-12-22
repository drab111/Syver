//
//  ForceUpdateSheet.swift
//  Syver
//
//  Created by Wiktor Drab on 20/12/2025.
//

import SwiftUI

struct ForceUpdateSheet: View {
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    
    var body: some View {
        ZStack {
            BackgroundView()
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                Text("A new version is required")
                    .font(.headline)
                
                DetailCard(
                    title: "Update Now",
                    subtitle: "Open in the App Store",
                    system: "arrow.down.app.fill",
                    isDark: isDark,
                    destination: URL(string: "itms-apps://apps.apple.com/app/id6744258944")!,
                    action: nil
                )
                .frame(maxWidth: .infinity)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 20)
        }
        .presentationDetents([.height(180)])
        .interactiveDismissDisabled(true)
        .presentationDragIndicator(.hidden)
    }
}
