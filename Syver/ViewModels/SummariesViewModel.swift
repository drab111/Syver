//
//  SummariesViewModel.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import Combine
import SwiftUI

@MainActor
final class SummariesViewModel: ObservableObject {
    // MARK: - Properties
    // UI State
    @Published var summaries: [Summary] = []
    @Published var isLoading: Bool = false
    @Published var isCloudAvailable: Bool = true
    @Published var showSyncErrorAlert: Bool = false
    private var hasShownSyncErrorThisSession: Bool = false
    
    // Filters
    @Published var searchText: String = ""
    @Published var selectedCategory: String = "All"
    private var searchTask: Task<Void, Never>?
    private var cancellables: Set<AnyCancellable> = []
    
    // Pagination
    @Published var canLoadMore = true
    private let pageSize = 20
    private var currentPage = 0
    
    // Available categories
    let categories = ["All"] + SummaryCategory.allCases.map { $0.rawValue }
    
    // MARK: - Dependencies
    private weak var coordinator: AppCoordinating?
    private let dataStoreService: DataStoreServiceProtocol
    private let cloudAvailabilityService: CloudAvailabilityServiceProtocol
    private let cloudImportService: CloudImportServiceProtocol
    
    
    init(coordinator: AppCoordinating, dataStoreService: DataStoreServiceProtocol, cloudAvailabilityService: CloudAvailabilityServiceProtocol, cloudImportService: CloudImportServiceProtocol) {
        self.coordinator = coordinator
        self.dataStoreService = dataStoreService
        self.cloudAvailabilityService = cloudAvailabilityService
        self.cloudImportService = cloudImportService
        
        // React to search text and category changes with debounce
        Publishers
            .CombineLatest(
                $searchText
                    .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
                    .removeDuplicates(),
                $selectedCategory
                    .removeDuplicates()
            )
            .dropFirst() // skip first load in init
            .sink { [weak self] _, _ in
                self?.searchTask?.cancel()
                self?.searchTask = Task { await self?.loadSummaries(reset: true) }
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Data Loading
    func loadMoreContent() async {
        searchTask?.cancel()
        await loadSummaries(reset: false)
    }
    
    func loadSummaries(reset: Bool) async {
        if reset {
            currentPage = 0
            canLoadMore = true
            summaries = []
        }
        
        guard !isLoading && (canLoadMore || reset) else { return }
        
        isLoading = true
        defer { isLoading = false }
        
        if let newItems = try? await dataStoreService.fetchSummariesPaged(offset: currentPage * pageSize, limit: pageSize, category: selectedCategory, searchText: searchText) {
            if Task.isCancelled { return }
            
            canLoadMore = false // flag for multiple view refreshes when pageSize is small
            withAnimation {
                if reset {
                    summaries = newItems
                } else { summaries.append(contentsOf: newItems) }
            }
            canLoadMore = true
            
            // Check if we fetched a full batch - if fewer, it means we've reached the end of the database
            canLoadMore = newItems.count == pageSize
            if canLoadMore { currentPage += 1 }
        }
    }
    
    func syncPendingSummaries() async {
        showSyncErrorAlert = false
        
        do {
            let pendingItems = try await cloudImportService.fetchPendingSummaries()
            guard !pendingItems.isEmpty else { return }
            
            var processedItems: [PendingSummaryDTO] = []
            
            var didAddNew = false // check if new data arrived and refresh the view
            for item in pendingItems {
                let exists = dataStoreService.summaryExists(id: item.id)
                
                try dataStoreService.importSummary(dto: item)
                processedItems.append(item)
                
                if !exists { didAddNew = true }
            }
            
            if !processedItems.isEmpty {
                await cloudImportService.deletePendingSummaries(processedItems)
            }
            
            if didAddNew { // refresh the view only when new data is received
                await loadSummaries(reset: true)
            }
            
            // reset session flag if sync was successful
            hasShownSyncErrorThisSession = false
        } catch {
            if !hasShownSyncErrorThisSession {
                showSyncErrorAlert = true
                hasShownSyncErrorThisSession = true
            }
        }
    }
    
    // MARK: - Summaries actions
    func createSummary() async {
        if let summary = try? await dataStoreService.createSummary(url: "https://example.com", text: "New Summary", category: "Unknown") {
            searchTask?.cancel()
            Task { await loadSummaries(reset: true) }
            coordinator?.push(.details(summary))
        }
    }
    
    func deleteSummary(_ summary: Summary) async {
        try? await dataStoreService.deleteSummary(summary)
        withAnimation { summaries.removeAll { $0.id == summary.id } }
    }
    
    func openSummaryDetails(_ summary: Summary) { coordinator?.push(.details(summary)) }
    
    // MARK: - Cloud Status
    func refreshCloudStatus() async {
        await cloudAvailabilityService.refresh()
        withAnimation { isCloudAvailable = cloudAvailabilityService.isAvailable }
    }
    
    // MARK: - Navigation
    func goBack() { coordinator?.pop() }
}
