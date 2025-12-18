//
//  AutoScrollViewModel.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

@MainActor
final class AutoScrollViewModel: ObservableObject {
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
    
    // MARK: - Dependencies
    private weak var coordinator: AppCoordinating?
    private let preferencesService: PreferencesServiceProtocol
    
    init(coordinator: AppCoordinating, preferencesService: PreferencesServiceProtocol) {
        self.coordinator = coordinator
        self.preferencesService = preferencesService
    }
    
    // MARK: - Actions
    func refreshData() {
        self.autoScrollEnabled = preferencesService.autoScrollEnabled
        self.scrollSpeed = preferencesService.scrollSpeed
    }
    
    func goBack() { coordinator?.pop() }
}
