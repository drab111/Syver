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

    // AIModel caching
    func fetchAllModels() async throws -> [AIModel]
    func replaceAllModels(_ dtos: [AIModelDTO]) async throws -> [AIModel]
    func updateModelCacheFetchedAt(_ date: Date) async throws
    func getModelCache() async throws -> AIModelCache?
}

@MainActor
final class DataStoreService: DataStoreServiceProtocol {
    private let context: ModelContext

    // wstrzykujemy kontekst przez inicjalizator (DI) — testowalność i brak zależności od SwiftUI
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
        
        // we need to handle the logic: (category matches OR is "All") AND (search is empty OR text matches)
        let predicate = #Predicate<Summary> { summary in
            // category
            (filterCategory == nil || summary.category == filterCategory!) &&
            
            // search
            (isSearchEmpty ||
             summary.text.localizedStandardContains(search) ||
             summary.url.localizedStandardContains(search) ||
             summary.category.localizedStandardContains(search))
        }
        
        var descriptor = FetchDescriptor<Summary>(predicate: predicate, sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        
        // pagination
        descriptor.fetchLimit = limit
        descriptor.fetchOffset = offset
        
        return try context.fetch(descriptor)
    }
    
    func createSummary(url: String, text: String, category: String) async throws -> Summary {
        let summary = Summary(url: url, text: text, category: category)
        summary.createdAt = Date()
        summary.updatedAt = Date()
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
    
    // MARK: - AIModel caching
    
    func fetchAllModels() async throws -> [AIModel] {
        let req = FetchDescriptor<AIModel>()
        return try context.fetch(req)
    }
    
    func replaceAllModels(_ dtos: [AIModelDTO]) async throws -> [AIModel] {
        // Strategy: delete all current AIModel objects and insert fresh ones
        let existing = try await fetchAllModels()
        for e in existing { context.delete(e) }
        
        for dto in dtos {
            let model = AIModel.fromDTO(dto)
            context.insert(model)
        }
        
        // update cache metadata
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
