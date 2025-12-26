//
//  FakeCloudAvailabilityService.swift
//  Syver
//
//  Created by Wiktor Drab on 22/12/2025.
//

import Combine
@testable import Syver

@MainActor
final class FakeCloudAvailabilityService: ObservableObject, CloudAvailabilityServiceProtocol {
    // MARK: - Properties
    @Published private(set) var isAvailable: Bool = true
    
    // MARK: - Configuration
    var availabilityAfterRefresh: Bool = true // value that will be set after calling refresh()
    var delay: UInt64 = 0
    
    // MARK: - Spies
    private(set) var refreshCalled = false
    private(set) var refreshCallCount = 0
    
    // MARK: - Implementation
    func refresh() async {
        refreshCalled = true
        refreshCallCount += 1
        
        if delay > 0 { try? await Task.sleep(nanoseconds: delay) }
        
        if Task.isCancelled { return }
        
        isAvailable = availabilityAfterRefresh
    }
}
