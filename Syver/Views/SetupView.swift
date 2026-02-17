//
//  SetupView.swift
//  Syver
//
//  Created by Wiktor Drab on 21/11/2025.
//

import SwiftUI

struct SetupView: View {
    @ObservedObject var setupVM: SetupViewModel
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    
    var body: some View {
        ZStack {
            BackgroundView()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    header
                    pathVisualization
                    benefitsSection
                    actionSection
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
            BackButton(isDark: isDark, action: setupVM.goBack)
            
            Text("Activation")
                .font(.largeTitle)
                .bold()
                .foregroundColor(isDark ? .white : .black)
                .padding(.leading, 8)
            
            Spacer()
        }
    }
    
    // MARK: - Path visualization section
    private var pathVisualization: some View {
        VStack(spacing: 12) {
            Text("Follow these steps in Settings")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(isDark ? .white : .black)
            
            HStack(spacing: 8) {
                stepItem(icon: "gear", text: "Settings")
                arrowItem
                stepItem(icon: "safari", text: "Safari")
                arrowItem
                stepItem(icon: "puzzlepiece.extension", text: "Extensions")
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(RoundedRectangle(cornerRadius: 12)
                .fill(isDark ? Color.black.opacity(0.2) : Color.black.opacity(0.06)))
        }
    }
        
    private func stepItem(icon: String, text: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(isDark ? .gray : Color(white: 0.3))
                .frame(width: 30, height: 30)
            Text(text)
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(isDark ? .white : .black)
        }
        .frame(maxWidth: .infinity)
    }
        
    private var arrowItem: some View {
        Image(systemName: "chevron.right")
            .font(.caption)
            .foregroundColor(isDark ? .gray : Color(white: 0.3))
    }
        
    // MARK: - Benefits Section
    private var benefitsSection: some View {
        VStack(spacing: 12) {
            Text("Then enable the features you want")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(isDark ? .white : .black)
            
            VStack(spacing: 16) {
                InstructionCard(
                    title: "Syver",
                    description: "Activates the Content Blocker to reduce intrusive ads and hidden trackers on supported sites",
                    isDark: isDark,
                    height: 120
                )
                
                InstructionCard(
                    title: "Syver Extension",
                    description: "Unlocks Auto Scroll, Cookie Clicker, and AI-powered page summaries",
                    isDark: isDark,
                    height: 120
                )
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 10)
    }
    
    // MARK: - Open settings section
    private var actionSection: some View {
        DetailCard(title: "Open iOS Settings", subtitle: "Complete setup", system: "gear", isDark: isDark, destination: URL(string: UIApplication.openSettingsURLString), action: nil)
    }
}

#if DEBUG
#Preview {
    SetupView(setupVM: SetupViewModel(coordinator: PreviewCoordinator()))
}
#endif
