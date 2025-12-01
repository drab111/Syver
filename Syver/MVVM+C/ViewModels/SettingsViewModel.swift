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
    
    @Published var autoScrollEnabled: Bool = false {
        didSet {
            if preferencesService.autoScrollEnabled != autoScrollEnabled {
                preferencesService.autoScrollEnabled = autoScrollEnabled
            }
        }
    }
    
    @Published var scrollSpeed: Double = 0.6 {
        didSet {
            if preferencesService.scrollSpeed != scrollSpeed {
                preferencesService.scrollSpeed = scrollSpeed
            }
        }
    }
    
    @Published var cookieClickerEnabled: Bool = false {
        didSet {
            if preferencesService.cookieClickerEnabled != cookieClickerEnabled {
                preferencesService.cookieClickerEnabled = cookieClickerEnabled
            }
        }
    }
    
    @Published var contentBlockerEnabled: Bool = false {
        didSet {
            if preferencesService.contentBlockerEnabled != contentBlockerEnabled {
                preferencesService.contentBlockerEnabled = contentBlockerEnabled
            }
        }
    }
    
    // MARK: - Theme Service Integration
    
    @Published var selectedTheme: String = "system"
    
    private weak var coordinator: AppCoordinating?
    private let themeService = ThemeService.shared
    private let preferencesService: PreferencesServiceProtocol
    
    init(coordinator: AppCoordinating, preferencesService: PreferencesServiceProtocol) {
        self.coordinator = coordinator
        self.selectedTheme = themeService.storedScheme
        self.preferencesService = preferencesService
        refreshData()
    }
    
    // MARK: - Actions
    
    func refreshData() {
        self.autoScrollEnabled = preferencesService.autoScrollEnabled
        self.scrollSpeed = preferencesService.scrollSpeed
        self.cookieClickerEnabled = preferencesService.cookieClickerEnabled
        self.contentBlockerEnabled = preferencesService.contentBlockerEnabled
    }
    
    func updateTheme(_ scheme: String) {
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedTheme = scheme
            themeService.storedScheme = scheme
        }
    }
    
    // MARK: - Navigation
    
    func goBack() { coordinator?.pop() }
}
