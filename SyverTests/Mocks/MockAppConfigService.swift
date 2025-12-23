//
//  MockAppConfigService.swift
//  Syver
//
//  Created by Wiktor Drab on 22/12/2025.
//

@testable import Syver

final class MockAppConfigService: AppConfigServiceProtocol {
    // MARK: - Configuration
    var minVersionToReturn: String = "0.0"
    var errorToThrow: Error?
    var delay: UInt64 = 0
    
    // MARK: - Spies
    private(set) var fetchMinVersionCalled = false
    private(set) var fetchMinVersionCallCount = 0
    
    // MARK: - Implementation
    func fetchMinVersion() async throws -> String {
        fetchMinVersionCalled = true
        fetchMinVersionCallCount += 1
        
        if delay > 0 { try await Task.sleep(nanoseconds: delay) }
        
        if Task.isCancelled { throw CancellationError() }
        
        if let errorToThrow { throw errorToThrow }
        
        return minVersionToReturn
    }
}
