//
//  SettingsViewModel.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

@MainActor
final class SettingsViewModel: ObservableObject {
    
    // MARK: - App Storage (Features)
    
    @AppStorage("autoScrollEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    var autoScrollEnabled: Bool = false
    
    @AppStorage("scrollSpeed", store: UserDefaults(suiteName: "group.com.drab.syver"))
    var scrollSpeed: Double = 0.6
    
    @AppStorage("cookieClickerEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    var cookieClickerEnabled: Bool = false
    
    @AppStorage("contentBlockerEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    var contentBlockerEnabled: Bool = false
    
    // MARK: - Theme Service Integration
    
    @Published var selectedTheme: String = "system"
    
    private let themeService = ThemeService.shared
    private weak var coordinator: AppCoordinating?
    
    init(coordinator: AppCoordinating) {
        self.coordinator = coordinator
        self.selectedTheme = themeService.storedScheme
    }
    
    // MARK: - Actions
    
    func updateTheme(_ scheme: String) {
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedTheme = scheme
            themeService.storedScheme = scheme
        }
    }
    
    // MARK: - Navigation
    
    func goBack() { coordinator?.pop() }
}
