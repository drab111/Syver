//
//  ORAboutViewModel.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

@MainActor
final class ORAboutViewModel: ObservableObject {
    // MARK: - Dependencies
    private weak var coordinator: AppCoordinating?
    
    init(coordinator: AppCoordinating) {
        self.coordinator = coordinator
    }
    
    // MARK: - Navigation actions
    func openOpenRouterPage() {
        guard let url = URL(string: "https://openrouter.ai") else { return }
        coordinator?.presentSheet(.safari(url))
    }
    
    func openAPIKeySettings() {
        coordinator?.push(.orapi)
    }
    
    func openModelSelection() {
        coordinator?.push(.ormodel)
    }
    
    func goBack() {
        coordinator?.pop()
    }
}
