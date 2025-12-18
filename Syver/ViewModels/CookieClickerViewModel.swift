//
//  CookieClickerViewModel.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

@MainActor
final class CookieClickerViewModel: ObservableObject {
    // MARK: - Properties
    @Published var cookieClickerEnabled: Bool = false {
        didSet {
            if preferencesService.cookieClickerEnabled != cookieClickerEnabled {
                preferencesService.cookieClickerEnabled = cookieClickerEnabled
            }
        }
    }
    
    @Published var selectedPriority: CookieAction = .priorityReject {
        didSet {
            if preferencesService.cookieClickerAction != selectedPriority {
                preferencesService.cookieClickerAction = selectedPriority
            }
        }
    }
    
    @Published var cookieClickerCounter: Int = 0 {
        didSet {
            if preferencesService.cookieClickerCounter != cookieClickerCounter {
                preferencesService.cookieClickerCounter = cookieClickerCounter
            }
        }
    }
    
    // Convenient list for displaying options in a view
    let availablePriorities = CookieAction.allCases
    
    // MARK: - Dependencies
    private weak var coordinator: AppCoordinating?
    private let preferencesService: PreferencesServiceProtocol
    
    init(coordinator: AppCoordinating, preferencesService: PreferencesServiceProtocol) {
        self.coordinator = coordinator
        self.preferencesService = preferencesService
        refreshData()
    }
    
    // MARK: - Actions
    func refreshData() {
        self.cookieClickerEnabled = preferencesService.cookieClickerEnabled
        self.selectedPriority = preferencesService.cookieClickerAction
        self.cookieClickerCounter = preferencesService.cookieClickerCounter
    }

    func resetCounter() { cookieClickerCounter = 0 }
    
    func goBack() { coordinator?.pop() }
}
