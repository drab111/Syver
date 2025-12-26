//
//  FakeDataStoreService.swift
//  Syver
//
//  Created by Wiktor Drab on 22/12/2025.
//

import Foundation
@testable import Syver

@MainActor
final class FakeDataStoreService: DataStoreServiceProtocol {
    // MARK: Properties (in-memory storage)
    private(set) var summaries: [Summary] = []
    private(set) var models: [AIModel] = []
    private(set) var modelCache: AIModelCache?
    
    // MARK: - Configuration
    var errorToThrow: Error?
    var delay: UInt64 = 0
    
    // MARK: - Spies
    private(set) var fetchSummariesCalled = false
    private(set) var fetchSummariesPagedCalled = false
    private(set) var createSummaryCalled = false
    private(set) var updateSummaryCalled = false
    private(set) var deleteSummaryCalled = false
    private(set) var importSummaryCalled = false
    private(set) var fetchSummariesPagedCalledCount = 0
    private(set) var lastUpdatedURL: String?
    
    // MARK: - Helpers
    private func simulateDelayAndCancellation() async throws {
        if delay > 0 { try await Task.sleep(nanoseconds: delay) }
        if Task.isCancelled { throw CancellationError() }
        if let errorToThrow { throw errorToThrow }
    }
    
    // MARK: - Summaries
    func fetchSummaries(sortedBy: SortDescriptor<Summary>) async throws -> [Summary] {
        fetchSummariesCalled = true
        try await simulateDelayAndCancellation()
        return summaries.sorted(using: [sortedBy])
    }
    
    func fetchSummariesPaged(offset: Int, limit: Int, category: String, searchText: String) async throws -> [Summary] {
        fetchSummariesPagedCalled = true
        fetchSummariesPagedCalledCount += 1
        try await simulateDelayAndCancellation()
        
        let filtered = summaries.filter { summary in
            let categoryMatch = category == "All" || summary.category == category
            
            let search = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let searchMatch = search.isEmpty ||
            summary.text.localizedStandardContains(search) ||
            summary.url.localizedStandardContains(search) ||
            summary.category.localizedStandardContains(search)
            
            return categoryMatch && searchMatch
        }
        
        let sorted = filtered.sorted { $0.createdAt > $1.createdAt }
        return Array(sorted.dropFirst(offset).prefix(limit))
    }
    
    func createSummary(url: String, text: String, category: String) async throws -> Summary {
        createSummaryCalled = true
        try await simulateDelayAndCancellation()
        
        let summary = Summary(url: url, text: text, category: category, createdAt: Date())
        summaries.append(summary)
        return summary
    }
    
    func updateSummary(_ summary: Summary, url: String, text: String, category: String) async throws {
        updateSummaryCalled = true
        lastUpdatedURL = url
        try await simulateDelayAndCancellation()
        
        summary.url = url
        summary.text = text
        summary.category = category
        summary.updatedAt = Date()
    }
    
    func deleteSummary(_ summary: Summary) async throws {
        deleteSummaryCalled = true
        try await simulateDelayAndCancellation()
        
        summaries.removeAll { $0.id == summary.id }
    }
    
    func summaryExists(id: UUID) -> Bool {
        summaries.contains { $0.id == id }
    }
    
    func importSummary(dto: PendingSummaryDTO) throws {
        importSummaryCalled = true
        guard !summaryExists(id: dto.id) else { return }
        
        let summary = Summary(id: dto.id, url: dto.url, text: dto.text, category: dto.category, createdAt: dto.createdAt)
        summaries.append(summary)
    }
    
    // MARK: - AIModel cache
    func fetchAllModels() async throws -> [AIModel] {
        try await simulateDelayAndCancellation()
        return models
    }
    
    func replaceAllModels(_ dtos: [AIModelDTO]) async throws -> [AIModel] {
        try await simulateDelayAndCancellation()
        
        var seen = Set<String>()
        models = dtos
            .filter { seen.insert($0.id).inserted }
            .map { AIModel.fromDTO($0) }
        
        try await updateModelCacheFetchedAt(Date())
        return models
    }
    
    func updateModelCacheFetchedAt(_ date: Date) async throws {
        try await simulateDelayAndCancellation()
        
        if let cache = modelCache {
            cache.lastFetchedAt = date
        } else { modelCache = AIModelCache(lastFetchedAt: date, ttlHours: 6) }
    }
    
    func getModelCache() async throws -> AIModelCache? {
        try await simulateDelayAndCancellation()
        return modelCache
    }
}
