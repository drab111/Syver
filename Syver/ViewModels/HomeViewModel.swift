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
    
    // MARK: - Properties
    @Published private(set) var modelsState: ModelsState = .idle
    @Published var isLoading: Bool = false
    @Published var alertError: Bool = false
    @Published var hasAcceptedTerms: Bool = false { didSet { preferencesService.hasAcceptedTerms = hasAcceptedTerms } }
    @Published var selectedModelName: String = "—" {
        didSet {
            if preferencesService.selectedModel != selectedModelName {
                preferencesService.selectedModel = selectedModelName
            }
        }
    }
    
    private var hasCheckedMinVersion = false
    private var hasSyncedOnLaunch = false
    var models: [AIModel] { // computed property
        switch modelsState {
        case .loaded(let models): return models
        default: return []
        }
    }
    
    // MARK: - Dependencies
    private weak var coordinator: AppCoordinating? // weak to avoid retain cycle
    private let dataStoreService: DataStoreServiceProtocol
    private let aiModelService: AIModelServiceProtocol
    private let cloudImportService: CloudImportServiceProtocol
    private let appReviewService: AppReviewServiceProtocol
    private let appConfigService: AppConfigServiceProtocol
    private let preferencesService: PreferencesServiceProtocol
    
    init(coordinator: AppCoordinating, dataStoreService: DataStoreServiceProtocol, aiModelService: AIModelServiceProtocol, cloudImportService: CloudImportServiceProtocol, appReviewService: AppReviewServiceProtocol, appConfigService: AppConfigServiceProtocol, preferencesService: PreferencesServiceProtocol) {
        self.coordinator = coordinator
        self.dataStoreService = dataStoreService
        self.aiModelService = aiModelService
        self.cloudImportService = cloudImportService
        self.appReviewService = appReviewService
        self.appConfigService = appConfigService
        self.preferencesService = preferencesService
        self.hasAcceptedTerms = preferencesService.hasAcceptedTerms
        preferencesService.summariesOpenCount += 1
        refreshData()
        Task { await syncPendingSummariesSilent() }
    }
    
    // MARK: - AI models actions
    func refreshData() { selectedModelName = preferencesService.selectedModel }
    
    func loadModels() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        
        // Attempt to fetch locally (use try? because a local error does not block us)
        if let localModels = try? await dataStoreService.fetchAllModels(), !localModels.isEmpty {
            let sorted = localModels.sorted(by: { $0.name < $1.name })
            modelsState = .loaded(sorted)
            
            // Background fetching when data is outdated
            await checkCacheTTL()
            return
        }
        
        // If local storage is empty - fetch from the network
        await performRemoteFetch(force: false)
    }
    
    func refreshModels() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        
        await performRemoteFetch(force: true)
    }
    
    private func performRemoteFetch(force: Bool, silently: Bool = false) async {
        do {
            let dtos = try await aiModelService.fetchModels(forceRefresh: force)
            let newModels = try await dataStoreService.replaceAllModels(dtos)
            let sorted = newModels.sorted(by: { $0.name < $1.name })
            if sorted.isEmpty {
                modelsState = .empty
            } else { modelsState = .loaded(sorted) }
        } catch {
            guard !silently else { return }
            // Keep existing data if available, show error as a toast
            // If no data exists, show error state
            if !models.isEmpty {
                alertError = true
                modelsState = .loaded(models)
            } else { modelsState = .error(error.localizedDescription) }
        }
    }
    
    private func checkCacheTTL() async {
        let cache = try? await dataStoreService.getModelCache()
        let shouldRefresh = cache?.isExpired ?? true

        if shouldRefresh {
            await performRemoteFetch(force: true, silently: true)
        }
    }
    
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
    
    // MARK: - Pending summaries actions
    func syncPendingSummariesSilent() async {
        guard !hasSyncedOnLaunch else { return }
        hasSyncedOnLaunch = true
        
        do {
            let pendingItems = try await cloudImportService.fetchPendingSummaries()
            guard !pendingItems.isEmpty else { return }
            
            var processedItems: [PendingSummaryDTO] = []
            
            for item in pendingItems {
                try dataStoreService.importSummary(dto: item)
                processedItems.append(item)
            }
            
            if !processedItems.isEmpty {
                await cloudImportService.deletePendingSummaries(processedItems)
            }
        } catch { print("Silent sync error: \(error.localizedDescription)") }
    }
    
    // MARK: - App Updates
    func checkForUpdates() async {
        guard !hasCheckedMinVersion else { return }
        hasCheckedMinVersion = true
        
        let minVersionToCheck: String
        
        do { // fetch the latest required version from the server
            let fetchedVersion = try await appConfigService.fetchMinVersion()
            preferencesService.cachedMinReqVersion = fetchedVersion
            minVersionToCheck = fetchedVersion
        } catch { // network error – fall back to the last cached version
            print("Update check failed (\(error.localizedDescription)), using cached policy.")
            minVersionToCheck = preferencesService.cachedMinReqVersion
        }
        
        let currentVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "0.0"
        
        // Compare the current app version with the minimum required version using numeric comparison
        let result = currentVersion.compare(minVersionToCheck, options: .numeric)
        if result == .orderedAscending {
            openForceUpdateSheet()
        }
    }
    
    // MARK: - Navigation actions
    func openInfo() { coordinator?.push(.info) }
    func openSettings() { coordinator?.push(.settings) }
    func openOverview() { coordinator?.push(.overview) }
    func openSetup() { coordinator?.push(.setup) }
    func openAutoScroll() { coordinator?.push(.autoscroll) }
    func openContentBlocker() { coordinator?.push(.blocker) }
    func openCookieClicker() { coordinator?.push(.clicker) }
    func openAISummaries() {
        coordinator?.push(.summaries)
        if preferencesService.summariesOpenCount == 15 { appReviewService.requestAppReview() }
    }
    func openORAbout() { coordinator?.push(.orabout) }
    func openORAPIKey() { coordinator?.push(.orapi) }
    func openORModel() { coordinator?.push(.ormodel) }
    
    func openOpenRouterPage() {
        guard let url = URL(string: "https://openrouter.ai") else { return }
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
    
    func openOpenRouterModelSheet(model: AIModel) {
        coordinator?.presentSheet(.ormodel(model))
    }
    
    func openForceUpdateSheet() {
        coordinator?.presentSheet(.update)
    }
}
