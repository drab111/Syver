//
//  SettingsViewModelTests.swift
//  Syver
//
//  Created by Wiktor Drab on 23/12/2025.
//

import XCTest
@testable import Syver

@MainActor
final class SettingsViewModelTests: XCTestCase {
    private var vm: SettingsViewModel!
    
    private var coordinator: SpyCoordinator!
    private var preferencesService: MockPreferencesService!
    private var themeService: MockThemeService!
    
    override func setUp() {
        super.setUp()
        coordinator = SpyCoordinator()
        preferencesService = MockPreferencesService()
        themeService = MockThemeService()
        themeService.storedScheme = "system"
        vm = SettingsViewModel(coordinator: coordinator, preferencesService: preferencesService, themeService: themeService)
    }
    
    override func tearDown() {
        vm = nil
        coordinator = nil
        preferencesService = nil
        themeService = nil
        super.tearDown()
    }
    
    // MARK: - Theme
    func test_updateTheme_updatesViewModelAndThemeService() {
        // Act
        vm.updateTheme("dark")
        
        // Assert
        XCTAssertEqual(vm.selectedTheme, "dark")
        XCTAssertEqual(themeService.storedScheme, "dark")
    }
}
