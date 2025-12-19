//
//  InfoViewModel.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

@MainActor
final class InfoViewModel: ObservableObject {
    // MARK: - Dependencies
    private weak var coordinator: AppCoordinating?
    
    init(coordinator: AppCoordinating) {
        self.coordinator = coordinator
    }
    
    // MARK: - External links (Safari Sheet)
    func openSupportHub() {
        guard let url = URL(string: "https://syver-support.notion.site/Syver-Support-2ce397c98d3b80a38c1dda601016c8ee") else { return }
        coordinator?.presentSheet(.safari(url))
    }
    
    func openPrivacyPolicy() {
        guard let url = URL(string: "https://syver-support.notion.site/Syver-2ce397c98d3b80baa0fec3be099fe6b8") else { return }
        coordinator?.presentSheet(.safari(url))
    }
    
    func openTermsOfService() {
        guard let url = URL(string: "https://syver-support.notion.site/Syver-2ce397c98d3b807d830cd8094bb37ad3") else { return }
        coordinator?.presentSheet(.safari(url))
    }
    
    // MARK: - Navigation actions
    func goBack() { coordinator?.pop() }
    
    func openOverview() { coordinator?.push(.overview) }
}
