//
//  HomeViewModel.swift
//  Syver
//
//  Created by Wiktor Drab on 21/11/2025.
//

import SwiftUI

struct ModelPreview: Identifiable, Hashable {
    var id: String
    var name: String
    var slug: String?
}

@MainActor
final class HomeViewModel: ObservableObject {
    // MARK: - Bindable (view) state
    @Published var searchText: String = ""
    @Published var recentSummaries: [RecentSummaryItem] = []
    @Published var modelsCountText: String = "…"
    @Published var isLoadingModels: Bool = false
    @Published var selectedModelDisplay: String = "—"
    @Published var modelsPreview: [ModelPreview] = []
    @Published var isLoading: Bool = false

    // Coordinator integration (weak to avoid retain cycle)
    private weak var coordinator: AppCoordinating?

    // sheet presentation (optional)
    @Published var presentedSheet: Sheet? = nil

    // Injected dependency - a simple closure that returns count of models (async)
    private let modelsFetcher: () async throws -> Int

    init(coordinator: AppCoordinating, modelsFetcher: @escaping () async throws -> Int = { 0 }) {
        self.coordinator = coordinator
        self.modelsFetcher = modelsFetcher
    }

    func start() {
        // initial data
        loadRecentSummaries()
        Task { await loadModelsCount() }
    }

    private func loadRecentSummaries() {
        // Replace with actual persistence (SwiftData or CloudKit)
        recentSummaries = [
            RecentSummaryItem(id: UUID(), url: "https://example.com/1", title: "Preview A", snippet: "Short summary..."),
            RecentSummaryItem(id: UUID(), url: "https://example.com/2", title: "Preview B", snippet: "Short summary...")
        ]
    }

    // MARK: - Navigation actions that forward to coordinator
    func openSetup() { coordinator?.push(.setup) }
    func openSummaries() { coordinator?.push(.home) /* replace with proper route */ }
    func openAISettings() { /* coordinator?.push(.aiSettings) once implemented */ }
    func openModelPicker() { /* present model picker sheet */ presentedSheet = .none /* placeholder */ }
    func startNewSummary() { /* show UI to start new summary */ }
    func openSummaryDetail(_ id: UUID) { /* route to detail: coordinator?.push(.summaryDetail(id: id)) */ }

    // MARK: - Models fetching
    func refreshModels(force: Bool = false) {
        isLoadingModels = true
        Task {
            do {
                let count = try await modelsFetcher()
                await MainActor.run {
                    self.modelsCountText = "\(count) models"
                    self.isLoadingModels = false
                }
            } catch {
                await MainActor.run {
                    self.modelsCountText = "error"
                    self.isLoadingModels = false
                }
            }
        }
    }

    private func loadModelsCount() async {
        isLoadingModels = true
        do {
            let count = try await modelsFetcher()
            self.modelsCountText = "\(count) models"
        } catch {
            self.modelsCountText = "error"
        }
        isLoadingModels = false
    }
    
    func selectModel(id: String) {}
}


// Minimal model for previews + UI
struct RecentSummaryItem: Identifiable, Hashable {
    let id: UUID
    let url: String
    let title: String
    let snippet: String
}
