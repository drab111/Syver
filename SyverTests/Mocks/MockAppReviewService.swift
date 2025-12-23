//
//  MockAppReviewService.swift
//  Syver
//
//  Created by Wiktor Drab on 22/12/2025.
//

@testable import Syver

@MainActor
final class MockAppReviewService: AppReviewServiceProtocol {
    // MARK: - Configuration
    var delay: UInt64 = 0
    
    // MARK: - Spies
    private(set) var requestAppReviewCalled = false
    private(set) var requestAppReviewCallCount = 0
    
    // MARK: - Implementation
    func requestAppReview() {
        requestAppReviewCalled = true
        requestAppReviewCallCount += 1
        
        if delay > 0 {
            // The function is not async, so a separate Task
            Task { try await Task.sleep(nanoseconds: delay) }
        }
    }
}
