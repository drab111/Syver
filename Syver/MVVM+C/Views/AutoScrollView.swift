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
    private var isDark: Bool { colorScheme == .dark }
    
    var body: some View {
        ZStack {
            BackgroundView()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    header
                    mainControlSection
                    visualGuideSection
                    instructionsSection
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
        }
        .navigationBarHidden(true)
        .task { autoscrollVM.refreshData() }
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
        }
    }
    
    // MARK: - Visual Guide
    private var visualGuideSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Gesture Guide")
            
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(isDark ? Color.black.opacity(0.2) : Color.black.opacity(0.06))
                
                Image("autoscrollPic")
                    .resizable()
                    .scaledToFit()
                    .padding(16)
                    .cornerRadius(12)
            }
            .frame(height: 220)
        }
    }
    
    // MARK: - Instructions
    private var instructionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("How it works")
            
            VStack(spacing: 12) {
                InstructionCard(
                    title: "Activation",
                    description: "After enabling Auto-Scroll, start it by performing a quick swipe on the page, as shown above.",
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
    
    // MARK: - Helpers
    
    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.headline)
            .foregroundColor(isDark ? .white : .black)
            .padding(.leading, 4)
    }
}

#Preview {
    AutoScrollView(autoscrollVM: AutoScrollViewModel(coordinator: AppCoordinator(), preferencesService: PreferencesService()))
}
