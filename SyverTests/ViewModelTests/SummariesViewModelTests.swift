//
//  SummariesViewModelTests.swift
//  Syver
//
//  Created by Wiktor Drab on 24/12/2025.
//

import CloudKit
import XCTest
@testable import Syver

@MainActor
final class SummariesViewModelTests: XCTestCase {
    private var vm: SummariesViewModel!
    
    private var coordinator: SpyCoordinator!
    private var dataStoreService: FakeDataStoreService!
    private var cloudAvailabilityService: FakeCloudAvailabilityService!
    private var cloudImportService: StubCloudImportService!
    
    override func setUp() {
        super.setUp()
        coordinator = SpyCoordinator()
        dataStoreService = FakeDataStoreService()
        cloudAvailabilityService = FakeCloudAvailabilityService()
        cloudImportService = StubCloudImportService()
        
        vm = SummariesViewModel(
            coordinator: coordinator,
            dataStoreService: dataStoreService,
            cloudAvailabilityService: cloudAvailabilityService,
            cloudImportService: cloudImportService
        )
    }
    
    override func tearDown() {
        vm = nil
        coordinator = nil
        dataStoreService = nil
        cloudAvailabilityService = nil
        cloudImportService = nil
        super.tearDown()
    }
    
    // MARK: - Loading & Pagination
    func test_loadSummaries_resetTrue_clearsExistingAndLoadsFirstPage() async {
        // Arrange
        if let initial = try? await dataStoreService.createSummary(url: "https://example.com", text: "Old", category: "Unknown") {
            await vm.loadSummaries(reset: false)
            _ = try? await dataStoreService.updateSummary(initial, url: "https://example.com", text: "New", category: "Unknown")
        } else { XCTFail("Initial summary should exist"); return }
        
        // Act
        await vm.loadSummaries(reset: true)
        
        // Assert
        XCTAssertEqual(vm.summaries.count, 1)
        XCTAssertEqual(vm.summaries.first?.text, "New")
    }
    
    func test_loadMoreContent_appendsDataAndIncrementsPage() async {
        // Arrange
        let totalItems = 25 // pageSize = 20
        for i in 0..<totalItems {
            _ = try? await dataStoreService.createSummary(url: "https://example.com", text: "T\(i)", category: "Unknown")
        }
        
        // Act: page 0
        await vm.loadSummaries(reset: true)
        XCTAssertEqual(vm.summaries.count, 20)
        XCTAssertTrue(vm.canLoadMore)
        
        // Act: page 1 (load more)
        await vm.loadMoreContent()
        
        // Assert
        XCTAssertEqual(vm.summaries.count, totalItems)
        XCTAssertFalse(vm.canLoadMore)
    }
    
    func test_pagination_stopsLoading_whenNoMoreData() async {
        // Act
        await vm.loadSummaries(reset: true)
        
        // Assert: should be false if first fetch returns less than pageSize
        XCTAssertFalse(vm.canLoadMore)
        XCTAssertEqual(dataStoreService.fetchSummariesPagedCalledCount, 1)
        
        // Assert: should not call service again if canLoadMore is false
        await vm.loadMoreContent()
        XCTAssertEqual(dataStoreService.fetchSummariesPagedCalledCount, 1)
    }
    
    func test_loadSummaries_ignoresCall_whenAlreadyLoading() async {
        // Arrange
        dataStoreService.delay = 1_000_000_000 // 1 sec
        
        // Act: two concurrent calls
        async let first: () = vm.loadSummaries(reset: true)
        async let second: () = vm.loadSummaries(reset: true)
        _ = await (first, second)
        
        // Assert
        XCTAssertEqual(dataStoreService.fetchSummariesPagedCalledCount, 1)
    }
    
    // MARK: - Search & Debounce
    func test_onSearchTextChanged_triggersDebouncedLoad() async throws {
        // Arrange
        _ = try? await dataStoreService.createSummary(url: "https://example.com", text: "Apple", category: "Unknown")
        
        // Act
        vm.searchText = "App"
        vm.onSearchTextChanged()
        
        // Wait for debounce (0.5s) + small margin
        try await Task.sleep(nanoseconds: 600_000_000)
        
        // Assert
        XCTAssertTrue(dataStoreService.fetchSummariesPagedCalled)
        XCTAssertEqual(vm.summaries.count, 1)
    }
    
    func test_onSearchTextChanged_cancelsPreviousTask() async throws {
        // Act: fast typing
        vm.onSearchTextChanged()
        vm.onSearchTextChanged()
        vm.onSearchTextChanged()
        
        // Assert
        try await Task.sleep(nanoseconds: 600_000_000)
        XCTAssertEqual(dataStoreService.fetchSummariesPagedCalledCount, 1)
    }
    
    // MARK: - Cloud Sync
    func test_syncPendingSummaries_success_importsAndClearsCloud() async {
        // Arrange
        let pending = PendingSummaryDTO(
            cloudRecordID: CKRecord.ID(recordName: UUID().uuidString),
            id: UUID(),
            url: "https://example.com",
            text: "CloudData",
            category: "test",
            createdAt: Date()
        )
        cloudImportService.pendingSummariesToReturn = [pending]
        
        // Act
        await vm.syncPendingSummaries()
        
        // Assert
        XCTAssertTrue(dataStoreService.importSummaryCalled)
        XCTAssertTrue(cloudImportService.deletePendingSummariesCalled)
        XCTAssertEqual(vm.summaries.first?.text, "CloudData")
    }
    
    func test_syncPendingSummaries_error_showsAlertOnlyOncePerSession() async {
        // Arrange
        cloudImportService.errorToThrow = NSError(domain: "CKError", code: 1)
        
        // Act 1: first failure
        await vm.syncPendingSummaries()
        XCTAssertTrue(vm.showSyncErrorAlert)
        
        // Reset alert state for UI
        vm.showSyncErrorAlert = false
        
        // Act 2: second failure
        await vm.syncPendingSummaries()
        
        // Assert: alert should not show again (session flag)
        XCTAssertFalse(vm.showSyncErrorAlert)
    }
    
    func test_syncPendingSummaries_doesNotReload_ifAllItemsAlreadyExist() async {
        // Arrange: simulate that the item is already in the database
        _ = try? await dataStoreService.createSummary(url: "https://example.com", text: "Existing", category: "Unknown")
        // Retrieve the ID of the created item from the fake data store
        let existingSummary = dataStoreService.summaries.first!
        
        let pending = PendingSummaryDTO(
            cloudRecordID: CKRecord.ID(recordName: UUID().uuidString),
            id: existingSummary.id, // the same ID
            url: "https://example.com",
            text: "Existing",
            category: "Unknown",
            createdAt: Date()
        )
        cloudImportService.pendingSummariesToReturn = [pending]
        
        // Act
        await vm.syncPendingSummaries()
        
        // Assert: should not reload UI if no new summaries were added
        XCTAssertFalse(dataStoreService.fetchSummariesPagedCalled)
    }
    
    // MARK: - CRUD & navigation actions
    func test_deleteSummary_removesFromListAndStore() async {
        // Arrange
        let s = Summary(url: "u", text: "To Delete", category: "All", createdAt: Date())
        vm.summaries = [s]
        
        // Act
        await vm.deleteSummary(s)
        
        // Assert
        XCTAssertTrue(vm.summaries.isEmpty)
        XCTAssertTrue(dataStoreService.deleteSummaryCalled)
    }
    
    func test_createSummary_success_navigatesToDetails() async {
        // Act
        await vm.createSummary()
        
        // Assert
        XCTAssertTrue(dataStoreService.createSummaryCalled)
        
        switch coordinator.pushedRoutes.last {
        case .details:
            break // OK
        default:
            XCTFail("Should push details route")
        }
    }
    
    // MARK: - Cloud Status
    func test_refreshCloudStatus_updatesAvailability() async {
        // Arrange
        cloudAvailabilityService.availabilityAfterRefresh = false
        
        // Act
        await vm.refreshCloudStatus()
        
        // Assert
        XCTAssertFalse(vm.isCloudAvailable)
        XCTAssertTrue(cloudAvailabilityService.refreshCalled)
    }
}
