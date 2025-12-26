//
//  SummaryDetailViewModelTests.swift
//  Syver
//
//  Created by Wiktor Drab on 24/12/2025.
//

import XCTest
@testable import Syver

@MainActor
final class SummaryDetailViewModelTests: XCTestCase {
    private var vm: SummaryDetailViewModel!
    private var summary: Summary!
    
    private var coordinator: SpyCoordinator!
    private var dataStoreService: FakeDataStoreService!
    
    override func setUp() {
        super.setUp()
        coordinator = SpyCoordinator()
        dataStoreService = FakeDataStoreService()
        
        summary = Summary(
            url: "https://example.com",
            text: "Original Text",
            category: "Unknown",
            createdAt: Date()
        )
        
        vm = SummaryDetailViewModel(
            coordinator: coordinator,
            summary: summary,
            dataStoreService: dataStoreService
        )
    }
    
    override func tearDown() {
        vm = nil
        summary = nil
        coordinator = nil
        dataStoreService = nil
        super.tearDown()
    }
    
    // MARK: - Edit Mode Logic
    func test_toggleEditMode_entersEditingState() {
        // Act
        vm.toggleEditMode()
        
        // Assert
        XCTAssertTrue(vm.isEditing)
        XCTAssertNil(vm.activeAlert)
    }
    
    func test_toggleEditMode_whenAlreadyEditing_showsCancelAlert() {
        // Arrange
        vm.isEditing = true
        
        // Act
        vm.toggleEditMode()
        
        // Assert
        XCTAssertEqual(vm.activeAlert, .cancelEditing)
        XCTAssertTrue(vm.isEditing) // should still be in editing mode until confirmed
    }
    
    func test_confirmCancelation_resetsValuesAndExitsEditMode() {
        // Arrange
        vm.isEditing = true
        vm.editedText = "Changed Text"
        
        // Act
        vm.confirmCancelation()
        
        // Assert
        XCTAssertFalse(vm.isEditing)
        XCTAssertEqual(vm.editedText, "Original Text") // values should reset to original summary data
        XCTAssertTrue(vm.isUrlValid)
    }
    
    func test_confirmCancelation_afterGoBack_popsCoordinator() {
        // Arrange
        vm.toggleEditMode()
        vm.goBack()
        
        // Act
        vm.confirmCancelation()
        
        // Assert
        XCTAssertTrue(coordinator.popCalled)
    }

    func test_confirmCancelation_afterToggleEdit_doesNotPopCoordinator() {
        // Arrange
        vm.toggleEditMode()
        vm.toggleEditMode() // shouldPopOnCancel = false
        
        // Act
        vm.confirmCancelation()
        
        // Assert
        XCTAssertFalse(coordinator.popCalled)
    }
    
    // MARK: - URL Validation
    func test_validateURL_withInvalidInputs() {
        // Arrange
        let invalidInputs = ["", "   ", "not_a_url", "http://", "space in.com"]
        
        for input in invalidInputs {
            vm.editedURL = input
            
            // Act
            vm.validateURL()
            
            // Assert
            XCTAssertFalse(vm.isUrlValid, "Input '\(input)' should be invalid")
        }
    }
    
    func test_validateURL_withValidInputs() {
        // Arrange: domains without a scheme are accepted and normalized during saving
        let validInputs = ["google.com", "https://apple.com", "www.test.pl", "http://internal-site"]
        
        for input in validInputs {
            vm.editedURL = input
            
            // Act
            vm.validateURL()
            
            // Assert
            XCTAssertTrue(vm.isUrlValid, "Input '\(input)' should be valid")
        }
    }
    
    // MARK: - Saving
    func test_saveChanges_addsHttpsPrefixIfMissing() async {
        // Arrange
        vm.isEditing = true
        vm.editedURL = "apple.com" // missing https://
        
        // Act
        await vm.saveChanges()
        
        // Assert
        XCTAssertTrue(dataStoreService.updateSummaryCalled)
        XCTAssertEqual(dataStoreService.lastUpdatedURL, "https://apple.com")
        XCTAssertFalse(vm.isEditing)
    }
    
    func test_saveChanges_trimsWhitespacesAndHandlesUpperCase() async {
        // Arrange
        vm.toggleEditMode()
        vm.editedURL = "  APPLE.COM  "
        
        // Act
        await vm.saveChanges()
        
        // Assert
        XCTAssertEqual(dataStoreService.lastUpdatedURL, "https://APPLE.COM")
    }
    
    func test_saveChanges_failsWithInvalidURL_doesNotExitEditMode() async {
        // Arrange
        vm.isEditing = true
        vm.editedURL = "" // empty URL
        
        // Act
        await vm.saveChanges()
        
        // Assert
        XCTAssertFalse(dataStoreService.updateSummaryCalled)
        XCTAssertFalse(vm.isUrlValid)
        XCTAssertTrue(vm.isEditing)
    }
    
    func test_saveChanges_onServiceError_staysInEditMode() async {
        // Arrange
        dataStoreService.errorToThrow = NSError(domain: "DBError", code: 500)
        vm.toggleEditMode()
        vm.editedText = "New Text"
        
        // Act
        await vm.saveChanges()
        
        // Assert: should remain in edit mode if save failed so user doesn't lose data
        XCTAssertTrue(vm.isEditing)
        XCTAssertEqual(vm.editedText, "New Text")
    }
    
    // MARK: - Actions & Navigation
    func test_deleteSummary_callsServiceAndPops() async {
        // Act
        await vm.deleteSummary()
        
        // Assert
        XCTAssertTrue(dataStoreService.deleteSummaryCalled)
        XCTAssertTrue(coordinator.popCalled)
    }
    
    func test_goBack_whenEditing_showsAlertInsteadOfPopping() {
        // Arrange
        vm.isEditing = true
        
        // Act
        vm.goBack()
        
        // Assert
        XCTAssertEqual(vm.activeAlert, .cancelEditing)
        XCTAssertFalse(coordinator.popCalled)
    }
    
    func test_openOriginalURL_presentsSafariSheet() {
        // Act
        vm.openOriginalURL()
        
        // Assert
        XCTAssertTrue(coordinator.presentedSheets.contains(.safari(URL(string: summary.url)!)))
    }
    
    // MARK: - Computed Properties
    func test_computedProperties_returnCorrectValues() {
        // Act
        let dateString = vm.formattedDate
        
        // Assert: formattedDate
        XCTAssertFalse(dateString.isEmpty)
        
        // Assert: hostName
        XCTAssertEqual(vm.hostName, "example.com")
    }
}
