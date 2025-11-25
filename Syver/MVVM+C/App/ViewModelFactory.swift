//
//  ViewModelFactory.swift
//  Syver
//
//  Created by Wiktor Drab on 20/11/2025.
//

import Foundation
import SwiftData

@MainActor
final class ViewModelFactory {
    private let modelContext: ModelContext
    private let dataStoreService: DataStoreServiceProtocol
    private let aiModelService: AIModelServiceProtocol
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
        self.dataStoreService = DataStoreService(context: modelContext)
        let apiClient = APIClient()
        self.aiModelService = AIModelService(apiClient: apiClient)
    }
    
    func makeHomeViewModel(coordinator: AppCoordinating) -> HomeViewModel {
        HomeViewModel(coordinator: coordinator, dataStoreService: dataStoreService, aiModelService: aiModelService)
    }
    
    func makeSetupViewModel(coordinator: AppCoordinating) -> SetupViewModel {
        SetupViewModel(coordinator: coordinator)
    }
}
