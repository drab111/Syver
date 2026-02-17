//
//  AutoScrollView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct AutoScrollView: View {
    @ObservedObject var autoscrollVM: AutoScrollViewModel
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.scenePhase) private var scenePhase
    private var isDark: Bool { colorScheme == .dark }
    
    var body: some View {
        ZStack {
            BackgroundView()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    header
                    mainControlSection
                    instructionsSection
                    visualGestureGuide
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
        }
        .navigationBarHidden(true)
        .task { autoscrollVM.refreshData() }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active { autoscrollVM.refreshData() }
        }
    }
    
    // MARK: - Header
    private var header: some View {
        HStack {
            BackButton(isDark: isDark, action: autoscrollVM.goBack)
            
            Text("Auto Scroll")
                .font(.largeTitle)
                .bold()
                .foregroundColor(isDark ? .white : .black)
                .padding(.leading, 8)
            
            Spacer()
        }
    }
    
    // MARK: - Main Control
    private var mainControlSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Configuration")
            
            ToggleRow(
                title: "Enable Auto Scroll",
                subtitle: "Hands-free web browsing",
                icon: "arrow.down.to.line.compact",
                isOn: $autoscrollVM.autoScrollEnabled,
                sliderValue: $autoscrollVM.scrollSpeed,
                isDark: isDark
            )
            
            Text("Requires the Syver Extension to be enabled in Safari")
                .font(.footnote)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.top, 4)
        }
    }
    
    // MARK: - Instructions
    private var instructionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("How it works")
            
            VStack(spacing: 12) {
                InstructionCard(
                    title: "Activation",
                    description: "After enabling Auto-Scroll, activate it by performing a quick horizontal swipe on the page",
                    isDark: isDark,
                    height: 120
                )
                
                InstructionCard(
                    title: "Pause",
                    description: "Touch and hold anywhere on the screen to pause Auto-Scroll",
                    isDark: isDark,
                    height: 120
                )
            }
        }
    }
    
    private var visualGestureGuide: some View {
        VStack(alignment: .leading, spacing: 20) {
            sectionTitle("Gesture Practice")
            VStack(alignment: .center, spacing: 4) {
                Text("Practice the activation gesture here")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(isDark ? .white : .black)
                
                Text("Make a quick horizontal swipe across the demo area below. When it feels natural, use the same gesture on a page in Safari to activate Auto Scroll")
                    .font(.footnote)
                    .foregroundColor(isDark ? .gray : Color(white: 0.3))
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 6)
            
            GestureCard(isDark: isDark)
                .frame(height: 100)
                .background(backgroundStyle)
        }
    }
    
    // MARK: - Helpers
    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.headline)
            .foregroundColor(isDark ? .white : .black)
            .padding(.leading, 4)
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

#if DEBUG
#Preview {
    AutoScrollView(autoscrollVM: AutoScrollViewModel(coordinator: PreviewCoordinator(), preferencesService: PreferencesService()))
}
#endif
