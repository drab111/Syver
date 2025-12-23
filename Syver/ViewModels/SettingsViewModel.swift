//
//  SettingsViewModel.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

@MainActor
final class SettingsViewModel: ObservableObject {
    // MARK: - Properties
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
    
    @Published var selectedTheme: String = "system"
    
    // MARK: - Dependencies
    private weak var coordinator: AppCoordinating?
    private let themeService: ThemeServiceProtocol
    private let preferencesService: PreferencesServiceProtocol
    
    init(coordinator: AppCoordinating, preferencesService: PreferencesServiceProtocol, themeService: ThemeServiceProtocol = ThemeService.shared) {
        self.coordinator = coordinator
        self.preferencesService = preferencesService
        self.themeService = themeService
        self.selectedTheme = themeService.storedScheme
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
    
    func goBack() { coordinator?.pop() }
}
