//
//  SetupViewModel.swift
//  Syver
//
//  Created by Wiktor Drab on 21/11/2025.
//

import SwiftUI

@MainActor
final class SetupViewModel: ObservableObject {
    // MARK: - Dependencies
    private weak var coordinator: AppCoordinating?
    
    init(coordinator: AppCoordinating) {
        self.coordinator = coordinator
    }
    
    // MARK: - Actions
    func goBack() { coordinator?.pop() }
}
