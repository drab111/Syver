//
//  CookieClickerView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct CookieClickerView: View {
    @ObservedObject var clickerVM: CookieClickerViewModel
    @State private var showResetAlert: Bool = false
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
                    prioritySelectionSection
                    counterSection
                    instructionsSection
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
        }
        .navigationBarHidden(true)
        .task { clickerVM.refreshData() }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active { clickerVM.refreshData() }
        }
    }
    
    // MARK: - Header
    private var header: some View {
        HStack {
            BackButton(isDark: isDark, action: clickerVM.goBack)
            
            Text("Cookie Clicker")
                .font(.largeTitle)
                .bold()
                .foregroundColor(isDark ? .white : .black)
                .padding(.leading, 8)
            
            Text("BETA")
                .font(.caption)
                .fontWeight(.heavy)
                .foregroundColor(.orange)
                .padding(.vertical, 4)
                .padding(.horizontal, 8)
                .background(RoundedRectangle(cornerRadius: 6).fill(Color.orange.opacity(0.15)))
            
            Spacer()
        }
    }
    
    // MARK: - Main Control Section
    private var mainControlSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Configuration")
            
            ToggleRow(
                title: "Enable Cookie Clicker",
                subtitle: "Automate cookie banner management",
                icon: "cursorarrow.click",
                isOn: $clickerVM.cookieClickerEnabled,
                sliderValue: nil,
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
    
    // MARK: - Priority Selection Section
    private var prioritySelectionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Action Priority")
            
            VStack {
                Picker("Action Priority", selection: $clickerVM.selectedPriority) {
                    ForEach(clickerVM.availablePriorities, id: \.self) { priority in
                        Text(priority.title)
                            .tag(priority)
                    }
                }
                .pickerStyle(.wheel)
                .padding(.horizontal, 8)
                .frame(height: 140)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(clickerVM.selectedPriority.description)
                        .font(.caption)
                        .foregroundColor(isDark ? .white.opacity(0.6) : .black.opacity(0.8))
                }
                .padding(.leading, 4)
                .padding(.top, 4)
            }
            .padding(.bottom, 10)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [(isDark ? Color.white.opacity(0.04) : Color.white.opacity(0.4)), Color.clear]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .blendMode(.overlay))
        }
    }
    
    // MARK: - Cookie Click Counter
    private var counterSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Activity")
            
            HStack(spacing: 12) {
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.title2)
                        .frame(width: 44, height: 44)
                        .background(RoundedRectangle(cornerRadius: 12).fill(isDark ? Color.white.opacity(0.03) : Color.white.opacity(0.15)))
                        .foregroundColor(isDark ? Color(white: 0.7) : Color(white: 0.35))
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Automated actions")
                            .bold()
                            .foregroundColor(isDark ? .white : .black)
                        
                        Text("\(clickerVM.cookieClickerCounter) performed")
                            .font(.caption)
                            .foregroundColor(isDark ? .gray : Color(white: 0.3))
                    }
                }
                
                Spacer()
                
                // Reset button
                Button { showResetAlert = true } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 14, weight: .semibold))
                        Text("Reset")
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 14)
                    .background(
                        Capsule()
                            .fill(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.06))
                    )
                    .foregroundColor(isDark ? .white : .black)
                }
                .buttonStyle(.plain)
            }
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 12)
                .fill(isDark ? Color.black.opacity(0.2) : Color.black.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color.white.opacity(isDark ? 0.03 : 0.06), lineWidth: 1)
            )
            .alert("Reset automated actions counter?", isPresented: $showResetAlert, actions: {
                Button("Reset", role: .destructive) { clickerVM.resetCounter() }
                Button("Cancel", role: .cancel) {}
            }, message: { Text("This will set the Cookie Clicker counter to zero") })
        }
    }
    
    // MARK: - Instructions
    private var instructionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Feature Details")
            
            InstructionCard(
                title: "Automated Consent Management",
                description: "This feature automatically attempts to handle cookie consent banners upon page load. The script uses sophisticated selectors to locate 'Accept' or 'Reject' buttons and executes the action based on your chosen priority",
                isDark: isDark,
                height: 200
            )
            
            InstructionCard(
                title: "Experimental Warning",
                description: "Cookie banner designs are highly inconsistent across websites, making reliable automation challenging. This feature is currently in 'Beta' and has an estimated success rate of around 50%. It may not work on all websites, and results depend on the banner's specific design",
                isDark: isDark,
                height: 200
            )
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
    CookieClickerView(clickerVM: CookieClickerViewModel(coordinator: PreviewCoordinator(), preferencesService: PreferencesService()))
}
#endif
