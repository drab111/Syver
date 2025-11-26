//
//  ContentBlockerViewModel.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

@MainActor
final class ContentBlockerViewModel: ObservableObject {
    private weak var coordinator: AppCoordinating?
    
    init(coordinator: AppCoordinating) {
        self.coordinator = coordinator
    }
}
