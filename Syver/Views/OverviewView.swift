//
//  OverviewView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct OverviewView: View {
    @ObservedObject var overviewVM: OverviewViewModel
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    
    var body: some View {
        ZStack {
            BackgroundView()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    header
                    introSection
                    featuresListSection
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
        }
        .navigationBarHidden(true)
    }
    
    // MARK: - Header
    private var header: some View {
        HStack {
            BackButton(isDark: isDark, action: overviewVM.goBack)
            
            Text("Overview")
                .font(.largeTitle)
                .bold()
                .foregroundColor(isDark ? .white : .black)
                .padding(.leading, 8)
            
            Spacer()
        }
    }
    
    // MARK: - Intro Section
    private var introSection: some View {
        VStack(spacing: 16) {
            InstructionCard(
                title: "About This Extension",
                description: "Syver is a Safari extension that adds several optional features to make browsing feel more effortless. It can support smoother reading, reduce visual clutter, handle recurring prompts on your behalf, and help you grasp the key points of long content more quickly",
                isDark: isDark,
                height: 180
            )
            
            DetailCard(title: "Enable Syver", subtitle: "Safari activation guide", system: "safari.fill", isDark: isDark, destination: nil) {
                overviewVM.openSetupGuide()
            }
        }
    }
    
    // MARK: - Features List
    private var featuresListSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Explore Features")
            
            VStack(spacing: 0) {
                FeatureCard(title: "Auto Scroll", subtitle: "Hands-free reading", icon: "arrow.down.to.line.compact", isDark: isDark, fullWidth: true) {
                    overviewVM.openAutoScroll()
                }
                FeatureCard(title: "Content Blocker", subtitle: "Reduce ads & trackers", icon: "nosign.app", isDark: isDark, fullWidth: true) {
                    overviewVM.openContentBlocker()
                }
                FeatureCard(title: "Cookie Clicker", subtitle: "Auto-handle cookie banners", icon: "cursorarrow.click", isDark: isDark, fullWidth: true) {
                    overviewVM.openCookieClicker()
                }
                FeatureCard(title: "AI Summaries", subtitle: "Save & sync to iCloud", icon: "text.magnifyingglass", isDark: isDark, fullWidth: true) {
                    overviewVM.openAISummaries()
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
    
    // MARK: - Helper
    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.headline)
            .foregroundColor(isDark ? .white : .black)
            .padding(.leading, 4)
    }
}

#if DEBUG
#Preview {
    OverviewView(overviewVM: OverviewViewModel(coordinator: PreviewCoordinator()))
}
#endif
