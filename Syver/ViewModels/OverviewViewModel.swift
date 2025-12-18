//
//  OverviewViewModel.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

@MainActor
final class OverviewViewModel: ObservableObject {
    // MARK: - Dependencies
    private weak var coordinator: AppCoordinating?
    
    init(coordinator: AppCoordinating) {
        self.coordinator = coordinator
    }
    
    // MARK: - Navigation Actions
    func goBack() {
        coordinator?.pop()
    }
    
    func openSetupGuide() {
        coordinator?.push(.setup)
    }
    
    func openAutoScroll() {
        coordinator?.push(.autoscroll)
    }
    
    func openContentBlocker() {
        coordinator?.push(.blocker)
    }
    
    func openCookieClicker() {
        coordinator?.push(.clicker)
    }
    
    func openAISummaries() {
        coordinator?.push(.summaries)
    }
}
