//
//  ContentBlockerViewModel.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

@MainActor
final class ContentBlockerViewModel: ObservableObject {
    // MARK: - Properties
    @Published var contentBlockerEnabled: Bool = false {
        didSet {
            if preferencesService.contentBlockerEnabled != contentBlockerEnabled {
                preferencesService.contentBlockerEnabled = contentBlockerEnabled
            }
        }
    }
    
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
        self.contentBlockerEnabled = preferencesService.contentBlockerEnabled
    }
    
    func goBack() { coordinator?.pop() }
}
