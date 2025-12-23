//
//  MockAIModelService.swift
//  Syver
//
//  Created by Wiktor Drab on 22/12/2025.
//

import Foundation
@testable import Syver

final class MockAIModelService: AIModelServiceProtocol {
    // MARK: - Properties
    let baseURL: URL = URL(string: "https://mock.base.url")!
    
    // MARK: - Configuration
    var modelsToReturn: [AIModelDTO] = []
    var errorToThrow: Error?
    var delay: UInt64 = 0 // artificial delay (nanoseconds)
    
    // MARK: - Spies
    private(set) var fetchModelsCalled = false
    private(set) var fetchModelsCallCount = 0
    private(set) var receivedForceRefresh: Bool?
    
    // MARK: - Implementation
    func fetchModels(forceRefresh: Bool) async throws -> [AIModelDTO] {
        fetchModelsCalled = true
        fetchModelsCallCount += 1
        receivedForceRefresh = forceRefresh
        
        if delay > 0 { try await Task.sleep(nanoseconds: delay) }
        
        if Task.isCancelled { throw CancellationError() }
        
        if let errorToThrow { throw errorToThrow }
        
        return modelsToReturn
    }
}
