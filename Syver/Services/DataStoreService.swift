//
//  DataStoreService.swift
//  Syver
//
//  Created by Wiktor Drab on 21/11/2025.
//

import Foundation
import SwiftData

@MainActor
protocol DataStoreServiceProtocol {
    // Summaries
    func fetchSummaries(sortedBy: SortDescriptor<Summary>) async throws -> [Summary]
    func fetchSummariesPaged(offset: Int, limit: Int, category: String, searchText: String) async throws -> [Summary]
    func createSummary(url: String, text: String, category: String) async throws -> Summary
    func updateSummary(_ summary: Summary, url: String, text: String, category: String) async throws
    func deleteSummary(_ summary: Summary) async throws
    func summaryExists(id: UUID) -> Bool
    func importSummary(dto: PendingSummaryDTO) throws

    // AIModel caching
    func fetchAllModels() async throws -> [AIModel]
    func replaceAllModels(_ dtos: [AIModelDTO]) async throws -> [AIModel]
    func updateModelCacheFetchedAt(_ date: Date) async throws
    func getModelCache() async throws -> AIModelCache?
}

@MainActor
final class DataStoreService: DataStoreServiceProtocol {
    private let context: ModelContext

    // Inject the context through the initializer (DI) — enables testability and avoids relying on SwiftUI
    init(context: ModelContext) {
        self.context = context
    }
    
    // MARK: - Summaries
    func fetchSummaries(sortedBy: SortDescriptor<Summary> = SortDescriptor(\.createdAt, order: .reverse)) async throws -> [Summary] {
        let req = FetchDescriptor<Summary>(sortBy: [sortedBy])
        return try context.fetch(req)
    }
    
    func fetchSummariesPaged(offset: Int, limit: Int, category: String, searchText: String) async throws -> [Summary] {
        let filterCategory = category == "All" ? nil : category
        let search = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        let isSearchEmpty = search.isEmpty
        
        // Need to handle the logic: (category matches OR is "All") AND (search is empty OR text matches)
        let predicate = #Predicate<Summary> { summary in
            // Category
            (filterCategory == nil || summary.category == filterCategory!) &&
            
            // Search
            (isSearchEmpty ||
             summary.text.localizedStandardContains(search) ||
             summary.url.localizedStandardContains(search) ||
             summary.category.localizedStandardContains(search))
        }
        
        var descriptor = FetchDescriptor<Summary>(predicate: predicate, sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        
        // Pagination
        descriptor.fetchLimit = limit
        descriptor.fetchOffset = offset
        
        return try context.fetch(descriptor)
    }
    
    func createSummary(url: String, text: String, category: String) async throws -> Summary {
        let summary = Summary(url: url, text: text, category: category, createdAt: Date())
        context.insert(summary)
        try context.save()
        return summary
    }
    
    func updateSummary(_ summary: Summary, url: String, text: String, category: String) async throws {
        summary.url = url
        summary.text = text
        summary.category = category
        summary.updatedAt = Date()
        try context.save()
    }
    
    func deleteSummary(_ summary: Summary) async throws {
        context.delete(summary)
        try context.save()
    }
    
    func summaryExists(id: UUID) -> Bool {
        var descriptor = FetchDescriptor<Summary>(predicate: #Predicate<Summary> { $0.id == id })
        descriptor.fetchLimit = 1
        // Count is faster than object fetching
        return (try? context.fetchCount(descriptor)) ?? 0 > 0
    }
    
    func importSummary(dto: PendingSummaryDTO) throws {
        guard !summaryExists(id: dto.id) else { return }
        
        let summary = Summary(id: dto.id, url: dto.url, text: dto.text, category: dto.category, createdAt: dto.createdAt)
        context.insert(summary)
        try context.save()
    }
    
    // MARK: - AIModel caching
    func fetchAllModels() async throws -> [AIModel] {
        let req = FetchDescriptor<AIModel>()
        return try context.fetch(req)
    }
    
    func replaceAllModels(_ dtos: [AIModelDTO]) async throws -> [AIModel] {
        // Deduplicate models
        var seen = Set<String>()
        var uniqueDTOs: [AIModelDTO] = []
        for dto in dtos {
            if seen.insert(dto.id).inserted {
                uniqueDTOs.append(dto)
            }
        }
        
        // Delete all current AIModel objects and insert fresh ones
        let existing = try await fetchAllModels()
        for model in existing { context.delete(model) }
        
        for dto in uniqueDTOs {
            let model = AIModel.fromDTO(dto)
            context.insert(model)
        }
        try context.save()
        
        // Update cache metadata
        try await updateModelCacheFetchedAt(Date())
        
        return try await fetchAllModels()
    }
    
    func updateModelCacheFetchedAt(_ date: Date) async throws {
        if let cache = try await getModelCache() {
            cache.lastFetchedAt = date
        } else {
            let newCache = AIModelCache(lastFetchedAt: date, ttlHours: 6)
            newCache.lastFetchedAt = date
            context.insert(newCache)
        }
        try context.save()
    }
    
    func getModelCache() async throws -> AIModelCache? {
        try context.fetch(FetchDescriptor<AIModelCache>()).first
    }
}
