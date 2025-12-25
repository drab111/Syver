//
//  ORAPIKeyViewModelTests.swift
//  Syver
//
//  Created by Wiktor Drab on 23/12/2025.
//

import XCTest
@testable import Syver

@MainActor
final class ORAPIKeyViewModelTests: XCTestCase {
    private var vm: ORAPIKeyViewModel!
    
    private var coordinator: SpyCoordinator!
    private var preferencesService: MockPreferencesService!
    
    override func setUp() {
        super.setUp()
        coordinator = SpyCoordinator()
        preferencesService = MockPreferencesService()
        vm = ORAPIKeyViewModel(coordinator: coordinator, preferencesService: preferencesService)
    }
    
    override func tearDown() {
        vm = nil
        coordinator = nil
        preferencesService = nil
        super.tearDown()
    }
    
    // MARK: - API Key Validation
    func test_isAPIKeyValid_whenEmpty_returnsTrue() {
        // Act
        vm.apiKey = ""
        
        // Assert
        XCTAssertTrue(vm.isAPIKeyValid)
    }
    
    func test_isAPIKeyValid_whenTooShort_returnsFalse() {
        // Act
        vm.apiKey = "sk-123"
        
        // Assert
        XCTAssertFalse(vm.isAPIKeyValid)
    }
    
    func test_isAPIKeyValid_whenMissingPrefix_returnsFalse() {
        // Act
        vm.apiKey = String(repeating: "a", count: 25)
        
        // Assert
        XCTAssertFalse(vm.isAPIKeyValid)
    }
    
    func test_isAPIKeyValid_whenValidKey_returnsTrue() {
        // Act
        vm.apiKey = "sk-" + String(repeating: "a", count: 25)
        
        // Assert
        XCTAssertTrue(vm.isAPIKeyValid)
    }
    
    // MARK: - Preferences sync
    func test_init_loadsAPIKeyFromPreferences() {
        // Act
        preferencesService.openRouterAPIKey = "sk-from-prefs"
        vm = ORAPIKeyViewModel(coordinator: coordinator, preferencesService: preferencesService)
        
        // Assert
        XCTAssertEqual(vm.apiKey, "sk-from-prefs")
    }
    
    func test_settingAPIKey_updatesPreferences() {
        // Act
        vm.apiKey = "sk-new-key"
        
        // Assert
        XCTAssertEqual(preferencesService.openRouterAPIKey, "sk-new-key")
    }
    
    func test_clearKey_clearsAPIKeyAndPreferences() {
        // Arrange
        vm.apiKey = "sk-some-key"
        
        // Act
        vm.clearKey()
        
        // Assert
        XCTAssertEqual(vm.apiKey, "")
        XCTAssertEqual(preferencesService.openRouterAPIKey, "")
    }
}
