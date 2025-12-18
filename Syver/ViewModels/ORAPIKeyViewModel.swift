//
//  ORAPIKeyViewModel.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

@MainActor
final class ORAPIKeyViewModel: ObservableObject {
    // MARK: - Properties
    @Published var isSecured: Bool = true
    @Published var apiKey: String = "" {
        didSet {
            if preferencesService.openRouterAPIKey != apiKey {
                preferencesService.openRouterAPIKey = apiKey
            }
        }
    }
    
    var isAPIKeyValid: Bool {
        guard !apiKey.isEmpty else { return true }
        return apiKey.count > 20 && apiKey.hasPrefix("sk-")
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
    func refreshData() { self.apiKey = preferencesService.openRouterAPIKey }
    
    func toggleSecurity() {
        withAnimation { isSecured.toggle() }
    }
    
    func clearKey() { apiKey = "" }
    
    func pasteFromClipboard() {
        if let string = UIPasteboard.general.string {
            apiKey = string
        }
    }
    
    func openOpenRouterKeys() {
        guard let url = URL(string: "https://openrouter.ai/keys") else { return }
        coordinator?.presentSheet(.safari(url))
    }
    
    func goBack() { coordinator?.pop() }
}
