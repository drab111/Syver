//
//  CookieClickerViewModelTests.swift
//  Syver
//
//  Created by Wiktor Drab on 23/12/2025.
//

import XCTest
@testable import Syver

@MainActor
final class CookieClickerViewModelTests: XCTestCase {
    private var vm: CookieClickerViewModel!
    
    private var coordinator: SpyCoordinator!
    private var preferencesService: FakePreferencesService!
    
    override func setUp() {
        super.setUp()
        coordinator = SpyCoordinator()
        preferencesService = FakePreferencesService()
        vm = CookieClickerViewModel(coordinator: coordinator, preferencesService: preferencesService)
    }
    
    override func tearDown() {
        vm = nil
        coordinator = nil
        preferencesService = nil
        super.tearDown()
    }
    
    // MARK: - Counter
    func test_resetCounter_setsCounterToZero() {
        // Arrange
        vm.cookieClickerCounter = 10
        
        // Act
        vm.resetCounter()
        
        // Assert
        XCTAssertEqual(vm.cookieClickerCounter, 0)
        XCTAssertEqual(preferencesService.cookieClickerCounter, 0)
    }
}
