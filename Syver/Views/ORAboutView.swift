//
//  ORAboutView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct ORAboutView: View {
    @ObservedObject var aboutVM: ORAboutViewModel
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    
    var body: some View {
        ZStack {
            BackgroundView()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    header
                    heroSection
                    setupStepsSection
                    usageExplanationSection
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
            BackButton(isDark: isDark, action: aboutVM.goBack)
            
            Text("OpenRouter")
                .font(.largeTitle)
                .bold()
                .foregroundColor(isDark ? .white : .black)
                .padding(.leading, 8)
            
            Spacer()
        }
    }
    
    // MARK: - Hero Section
    private var heroSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionTitle("Introduction")
            InstructionCard(
                title: "AI Summary Extension",
                description: "Set up OpenRouter once, choose your preferred AI model, and generate instant summaries directly from Safari — then save, view, and manage them anytime in the app",
                isDark: isDark,
                height: 160
            )
        }
    }
    
    // MARK: - Setup Steps
    private var setupStepsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionTitle("Setup Guide")
            
            VStack(spacing: 12) {
                TutorialStepRow(
                    stepNumber: "1",
                    title: "Get your Key",
                    description: "Create an account on OpenRouter and generate an API Key",
                    icon: "safari",
                    buttonTitle: "Open Website",
                    isDark: isDark,
                    action: aboutVM.openOpenRouterPage
                )
                
                TutorialStepRow(
                    stepNumber: "2",
                    title: "Connect Syver",
                    description: "Paste your API Key here to enable the connection",
                    icon: "key.fill",
                    buttonTitle: "Enter Key",
                    isDark: isDark,
                    action: aboutVM.openAPIKeySettings
                )
                
                TutorialStepRow(
                    stepNumber: "3",
                    title: "Select Model",
                    description: "Choose which AI model you want to use for summaries",
                    icon: "cpu",
                    buttonTitle: "Pick Model",
                    isDark: isDark,
                    action: aboutVM.openModelSelection
                )
            }
        }
    }
    
    // MARK: - How it works
    private var usageExplanationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("How it works")
            
            InstructionCard(
                title: "Privacy & Workflow",
                description: "When you tap 'Summarize' in the Safari extension, the page content is sent directly to OpenRouter using your personal API Key\n\nThe summary is generated on your account (using your credits) and sent back to Syver. We never see your key or your data",
                isDark: isDark,
                height: 220
            )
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
    ORAboutView(aboutVM: ORAboutViewModel(coordinator: PreviewCoordinator()))
}
#endif
