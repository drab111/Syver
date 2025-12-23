//
//  MockCloudImportService.swift
//  Syver
//
//  Created by Wiktor Drab on 22/12/2025.
//

@testable import Syver

final class MockCloudImportService: CloudImportServiceProtocol {
    // MARK: - Configuration
    var pendingSummariesToReturn: [PendingSummaryDTO] = []
    var errorToThrow: Error?
    var delay: UInt64 = 0
    
    // MARK: - Spies
    private(set) var fetchPendingSummariesCalled = false
    private(set) var fetchPendingSummariesCallCount = 0
    
    private(set) var deletePendingSummariesCalled = false
    private(set) var deletePendingSummariesCallCount = 0
    private(set) var deletedItems: [PendingSummaryDTO] = []
    
    // MARK: - Implementation
    func fetchPendingSummaries() async throws -> [PendingSummaryDTO] {
        fetchPendingSummariesCalled = true
        fetchPendingSummariesCallCount += 1
        
        if delay > 0 { try await Task.sleep(nanoseconds: delay) }
        
        if Task.isCancelled { throw CancellationError() }
        
        if let errorToThrow { throw errorToThrow }
        
        return pendingSummariesToReturn
    }
    
    func deletePendingSummaries(_ items: [PendingSummaryDTO]) async {
        deletePendingSummariesCalled = true
        deletePendingSummariesCallCount += 1
        deletedItems.append(contentsOf: items)
        
        if delay > 0 { try? await Task.sleep(nanoseconds: delay) }
        
        if Task.isCancelled { return }
    }
}
