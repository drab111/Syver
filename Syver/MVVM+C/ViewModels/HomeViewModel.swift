//
//  HomeViewModel.swift
//  Syver
//
//  Created by Wiktor Drab on 21/11/2025.
//

import SwiftUI

@MainActor
final class HomeViewModel: ObservableObject {
    enum ModelsState: Equatable { case idle, loaded([AIModel]), empty, error(String) }
    @Published private(set) var modelsState: ModelsState = .idle
    @Published var isLoading: Bool = false
    @Published var toastError: String? = nil
    @Published var selectedModelDisplay: String = "—"
    var models: [AIModel] { // computed property
        switch modelsState {
        case .loaded(let models): return models
        default: return []
        }
    }
    
    private let dataStoreService: DataStoreServiceProtocol
    private let aiModelService: AIModelServiceProtocol
    private weak var coordinator: AppCoordinating? // weak to avoid retain cycle
    
    init(coordinator: AppCoordinating, dataStoreService: DataStoreServiceProtocol, aiModelService: AIModelServiceProtocol) {
        self.coordinator = coordinator
        self.dataStoreService = dataStoreService
        self.aiModelService = aiModelService
    }
    
    func loadModels() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        
        // attempt to fetch locally (we use try? because a local error does not block us)
        if let localModels = try? await dataStoreService.fetchAllModels(), !localModels.isEmpty {
            let sorted = localModels.sorted(by: { $0.name < $1.name })
            modelsState = .loaded(sorted)
            return
        }
        
        // if local storage is empty - fetch from the network
        await performRemoteFetch(force: false)
    }
    
    func refreshModels() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        
        await performRemoteFetch(force: true)
    }
    
    private func performRemoteFetch(force: Bool) async {
        do {
            let dtos = try await aiModelService.fetchModels(forceRefresh: force)
            let newModels = try await dataStoreService.replaceAllModels(dtos)
            let sorted = newModels.sorted(by: { $0.name < $1.name })
            if sorted.isEmpty {
                modelsState = .empty
            } else { modelsState = .loaded(sorted) }
        } catch {
            // keep existing data if available, show error as a toast
            // if no data exists, show error state
            if !models.isEmpty {
                toastError = error.localizedDescription
                modelsState = .loaded(models)
            } else { modelsState = .error(error.localizedDescription) }
        }
    }
    
    
    
    // MARK: - Navigation actions that forward to coordinator
    func openSetup() { coordinator?.push(.setup) }
    func openSummaries() { coordinator?.push(.home) /* replace with proper route */ }
    func openAISettings() { /* coordinator?.push(.aiSettings) once implemented */ }
    func startNewSummary() { /* show UI to start new summary */ }
    func openSummaryDetail(_ id: UUID) { /* route to detail: coordinator?.push(.summaryDetail(id: id)) */ }
    
    
    func selectModel(id: String) {}
}
