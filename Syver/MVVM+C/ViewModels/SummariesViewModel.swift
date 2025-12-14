//
//  SummariesViewModel.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

@MainActor
final class SummariesViewModel: ObservableObject {
    // MARK: - Properties
    
    // UI State
    @Published var summaries: [Summary] = []
    @Published var isLoading: Bool = false
    @Published var isCloudAvailable: Bool = true
    
    // Filters
    @Published var searchText: String = ""
    @Published var selectedCategory: String = "All"
    
    // Pagination
    @Published var canLoadMore = true
    private let pageSize = 20
    private var currentPage = 0
    private var searchTask: Task<Void, Never>?
    
    // Dependencies
    private weak var coordinator: AppCoordinating?
    private let dataStoreService: DataStoreServiceProtocol
    private let cloudAvailabilityService: CloudAvailabilityServiceProtocol
    
    let categories = ["All"] + SummaryCategory.allCases.map { $0.rawValue }
    
    init(coordinator: AppCoordinating, dataStoreService: DataStoreServiceProtocol, cloudAvailabilityService: CloudAvailabilityServiceProtocol) {
        self.coordinator = coordinator
        self.dataStoreService = dataStoreService
        self.cloudAvailabilityService = cloudAvailabilityService
    }
    
    // MARK: - Data Loading
    
    func onSearchTextChanged() {
        // cancel the previous task (if the user is typing quickly)
        searchTask?.cancel()
        
        // create a new task
        searchTask = Task {
            // wait 0.5 seconds (debounce)
            try? await Task.sleep(nanoseconds: 500_000_000)
            
            // if the task has not been cancelled (because the user did not type another character), load the data
            if !Task.isCancelled { await loadSummaries(reset: true) }
        }
    }
    
    func onCategoryChanged() {
        searchTask?.cancel()
        Task { await loadSummaries(reset: true) }
    }
    
    func loadMoreContent() async { await loadSummaries(reset: false) }
    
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
            
            // check if we fetched a full batch - if fewer, it means we've reached the end of the database
            canLoadMore = newItems.count == pageSize
            if canLoadMore { currentPage += 1 }
        }
    }
    
    // MARK: - Actions
    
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
    
    func goBack() { coordinator?.pop() }
    
    // MARK: - Cloud Status
    
    func refreshCloudStatus() async {
        await cloudAvailabilityService.refresh()
        withAnimation { isCloudAvailable = cloudAvailabilityService.isAvailable }
    }
}
