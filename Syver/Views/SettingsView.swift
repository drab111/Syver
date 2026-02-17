//
//  SettingsView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var settingsVM: SettingsViewModel
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    
    var body: some View {
        ZStack {
            BackgroundView()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    header
                    appearanceSection
                    featuresSection
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
        }
        .navigationBarHidden(true)
        .task { settingsVM.refreshData() }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active { settingsVM.refreshData() }
        }
    }
    
    // MARK: - Header
    private var header: some View {
        HStack {
            BackButton(isDark: isDark, action: settingsVM.goBack)
            
            Text("Settings")
                .font(.largeTitle)
                .bold()
                .foregroundColor(isDark ? .white : .black)
                .padding(.leading, 8)
            
            Spacer()
        }
    }
    
    // MARK: - Appearance Section
    private var appearanceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Appearance")
            
            HStack(spacing: 12) {
                OptionButton(title: "System", icon: "iphone", isSelected: settingsVM.selectedTheme == "system", isDark: isDark) { settingsVM.updateTheme("system")
                }
                
                OptionButton(title: "Light", icon: "sun.max.fill", isSelected: settingsVM.selectedTheme == "light", isDark: isDark) { settingsVM.updateTheme("light")
                }
                
                OptionButton(title: "Dark", icon: "moon.fill", isSelected: settingsVM.selectedTheme == "dark", isDark: isDark) { settingsVM.updateTheme("dark")
                }
            }
        }
    }
    
    // MARK: - Features Section
    private var featuresSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Extension Features")
            
            VStack(spacing: 12) {
                ToggleRow(
                    title: "Auto Scroll",
                    subtitle: "Enable hands-free scrolling",
                    icon: "arrow.down.to.line.compact",
                    isOn: $settingsVM.autoScrollEnabled,
                    sliderValue: $settingsVM.scrollSpeed,
                    isDark: isDark
                )
                
                ToggleRow(
                    title: "Content Blocker",
                    subtitle: "Block generic ads & trackers",
                    icon: "nosign.app",
                    isOn: $settingsVM.contentBlockerEnabled,
                    sliderValue: nil,
                    isDark: isDark
                )
                
                ToggleRow(
                    title: "Cookie Clicker",
                    subtitle: "Auto-accept or reject cookies",
                    icon: "cursorarrow.click",
                    isOn: $settingsVM.cookieClickerEnabled,
                    sliderValue: nil,
                    isDark: isDark
                )
            }
            
            Text("Requires the Syver Extension to be enabled in Safari")
                .font(.footnote)
                .foregroundColor(isDark ? .white : .black)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .padding(.top, 4)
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
    SettingsView(settingsVM: SettingsViewModel(coordinator: PreviewCoordinator(), preferencesService: PreferencesService(), themeService: ThemeService()))
}
#endif
