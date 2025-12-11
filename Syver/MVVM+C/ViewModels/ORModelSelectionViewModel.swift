//
//  ORModelSelectionViewModel.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

@MainActor
final class ORModelSelectionViewModel: ObservableObject {
    // MARK: - State
    enum ViewState: Equatable { case idle, loaded([AIModel]), empty, error(String) }
    
    @Published private(set) var viewState: ViewState = .idle
    @Published var isLoading: Bool = false
    @Published var alertError: String? = nil
    
    // Filters
    @Published var searchText: String = ""
    @Published var showFreeOnly: Bool = false
    @Published var minContextLength: Double = 0 // slider value (0 to 400k)
    
    // Selection
    @Published var selectedModelName: String = "—" {
        didSet {
            if preferencesService.selectedModel != selectedModelName {
                preferencesService.selectedModel = selectedModelName
            }
        }
    }
    
    // Dependencies
    private weak var coordinator: AppCoordinating?
    private let dataStoreService: DataStoreServiceProtocol
    private let aiModelService: AIModelServiceProtocol
    private let preferencesService: PreferencesServiceProtocol
    
    private var allModels: [AIModel] = [] // cache for filtering
    private var isLoaded: Bool = false
    
    init(coordinator: AppCoordinating, dataStoreService: DataStoreServiceProtocol, aiModelService: AIModelServiceProtocol, preferencesService: PreferencesServiceProtocol) {
        self.coordinator = coordinator
        self.dataStoreService = dataStoreService
        self.aiModelService = aiModelService
        self.preferencesService = preferencesService
        refreshData()
    }
    
    // MARK: - Data Management
    
    func refreshData() { self.selectedModelName = preferencesService.selectedModel }
    
    func loadModels() async {
        guard !isLoaded, !isLoading else { return }
        isLoading = true
        defer {
            isLoaded = true
            isLoading = false
        }
        
        // attempt to fetch locally
        if let localModels = try? await dataStoreService.fetchAllModels(), !localModels.isEmpty {
            allModels = localModels.sorted(by: { $0.name < $1.name })
            updateFilteredList()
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
            allModels = newModels.sorted(by: { $0.name < $1.name })
            updateFilteredList()
        } catch {
            // keep existing data if available, show error as a toast
            // if no data exists, show error state
            if !allModels.isEmpty {
                alertError = error.localizedDescription
                updateFilteredList()
            } else { viewState = .error(error.localizedDescription) }
        }
    }
    
    // MARK: - Filtering Logic
    
    // Called whenever filters change or data updates
    var filteredModels: [AIModel] {
        allModels.filter { model in
            // 1. Search Text
            let matchesSearch = searchText.isEmpty || model.name.localizedCaseInsensitiveContains(searchText) || model.id.localizedCaseInsensitiveContains(searchText) || model.details?.localizedCaseInsensitiveContains(searchText) ?? false
            
            // 2. Free Only
            let matchesPricing = !showFreeOnly || isModelFree(model)
            
            // 3. Context Length
            let matchesContext = Double(model.contextLength ?? 0) >= minContextLength
            
            return matchesSearch && matchesPricing && matchesContext
        }
    }
    
    private func updateFilteredList() {
        if filteredModels.isEmpty {
            viewState = allModels.isEmpty ? .empty : .loaded([]) // loaded but filtered out everything
        } else { viewState = .loaded(filteredModels) }
    }
    
    // Helper logic to determine if "Free"
    func isModelFree(_ model: AIModel) -> Bool {
        guard let pricing = model.pricing else { return false } // assume not free if unknown
        
        for (_, valueRaw) in pricing {
            let value = valueRaw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if value == "free" || value.isEmpty { continue }
            let cost = Double(value) ?? Double.infinity
            if cost != 0 { return false }
        }
        
        return true
    }
    
    // MARK: - Other actions
    
    func selectModel(_ model: AIModel) {
        withAnimation {
            if model.name == selectedModelName {
                selectedModelName = "—"
                preferencesService.selectedModelID = "—"
            } else {
                selectedModelName = model.name
                preferencesService.selectedModelID = model.id
            }
        }
    }
    
    func openOpenRouterModelSheet(model: AIModel) {
        coordinator?.presentSheet(.ormodel(model))
    }
    
    func goBack() { coordinator?.pop() }
}
