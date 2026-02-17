//
//  ContentBlockerView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct ContentBlockerView: View {
    @ObservedObject var blockerVM: ContentBlockerViewModel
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
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
        }
        .navigationBarHidden(true)
        .task { blockerVM.refreshData() }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active { blockerVM.refreshData() }
        }
    }
    
    // MARK: - Header
    private var header: some View {
        HStack {
            BackButton(isDark: isDark, action: blockerVM.goBack)
            
            Text("Content Blocker")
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
                title: "Block Ads & Trackers",
                subtitle: "Reduces unwanted advertisements and tracking scripts",
                icon: "nosign.app",
                isOn: $blockerVM.contentBlockerEnabled,
                sliderValue: nil,
                isDark: isDark
            )
            
            Text("Requires the Syver to be enabled in Safari")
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
            sectionTitle("Feature Details")
            
            VStack(spacing: 12) {
                InstructionCard(
                    title: "Enhanced Privacy",
                    description: "Blocks intrusive ads and trackers by preventing requests to over 6,000 known tracking and ad domains before they load. Stopping these requests early significantly improves page performance and reduces data usage",
                    isDark: isDark,
                    height: 200
                )
                
                InstructionCard(
                    title: "How It Works",
                    description: "Syver applies a strict rule list directly to Safari, blocking requests from advertising and analytics domains so their scripts never load. All filtering is performed locally on your device, ensuring full privacy with no data sent to external servers",
                    isDark: isDark,
                    height: 200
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

#if DEBUG
#Preview {
    ContentBlockerView(blockerVM: ContentBlockerViewModel(coordinator: PreviewCoordinator(), preferencesService: PreferencesService()))
}
#endif
