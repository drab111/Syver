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
    @Published private(set) var summaries: [Summary] = []
    @Published var searchText: String = ""
    @Published var selectedCategory: String = "All"
    
    // Dependencies
    private weak var coordinator: AppCoordinating?
    private let dataStoreService: DataStoreServiceProtocol
    
    let categories = ["All", "Lifestyle", "Health", "Technology", "Politics", "Business", "Science", "Sports", "No Content", "Unknown"]
    
    init(coordinator: AppCoordinating, dataStoreService: DataStoreServiceProtocol) {
        self.coordinator = coordinator
        self.dataStoreService = dataStoreService
    }
    
    // MARK: - Data Loading
    
    func updateLocalCache(_ items: [Summary]) { summaries = items }
    
    // MARK: - Filtering Logic
    
    var filteredSummaries: [Summary] {
        summaries.filter { summary in
            // 1. Category Filter
            let categoryMatch = (selectedCategory == "All") || (summary.category == selectedCategory)
            
            // 2. Search Filter
            let searchMatch = searchText.isEmpty ||
            summary.text.localizedCaseInsensitiveContains(searchText) ||
            summary.url.localizedCaseInsensitiveContains(searchText) ||
            summary.category.localizedCaseInsensitiveContains(searchText)
            
            return categoryMatch && searchMatch
        }
    }
    
    // MARK: - Actions
    
    func createSummary() async {
        if let summary = try? await dataStoreService.createSummary(url: "https://example.com", text: "New Summary", category: "Unknown") {
            coordinator?.push(.details(summary))
        }
    }
    
    func deleteSummary(_ summary: Summary) async { try? await dataStoreService.deleteSummary(summary) }
    
    func openSummaryDetails(_ summary: Summary) { coordinator?.push(.details(summary)) }
    
    func goBack() { coordinator?.pop() }
}
