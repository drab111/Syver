//
//  HomeViewModelTests.swift
//  Syver
//
//  Created by Wiktor Drab on 23/12/2025.
//

import CloudKit
import XCTest
@testable import Syver

@MainActor
final class HomeViewModelTests: XCTestCase {
    private var vm: HomeViewModel!
    
    private var coordinator: SpyCoordinator!
    private var dataStoreService: MockDataStoreService!
    private var aiModelService: MockAIModelService!
    private var cloudImportService: MockCloudImportService!
    private var appReviewService: MockAppReviewService!
    private var appConfigService: MockAppConfigService!
    private var preferencesService: MockPreferencesService!
    
    override func setUp() {
        super.setUp()
        coordinator = SpyCoordinator()
        dataStoreService = MockDataStoreService()
        aiModelService = MockAIModelService()
        cloudImportService = MockCloudImportService()
        appReviewService = MockAppReviewService()
        appConfigService = MockAppConfigService()
        preferencesService = MockPreferencesService()
        
        vm = HomeViewModel(
            coordinator: coordinator,
            dataStoreService: dataStoreService,
            aiModelService: aiModelService,
            cloudImportService: cloudImportService,
            appReviewService: appReviewService,
            appConfigService: appConfigService,
            preferencesService: preferencesService
        )
    }
    
    override func tearDown() {
        vm = nil
        coordinator = nil
        preferencesService = nil
        appConfigService = nil
        appReviewService = nil
        cloudImportService = nil
        aiModelService = nil
        dataStoreService = nil
        super.tearDown()
    }
    
    // MARK: - AI models actions
    func test_loadModels_whenLocalCacheExists_loadsFromDataStore() async throws {
        // Arrange
        let dtoA = AIModelDTO(id: "a", slug: nil, name: "Alpha", description: nil, context_length: nil, pricing: nil)
        let dtoB = AIModelDTO(id: "b", slug: nil, name: "Beta", description: nil, context_length: nil, pricing: nil)
        _ = try await dataStoreService.replaceAllModels([dtoB, dtoA]) // intentionally unsorted
        
        // Precondition
        XCTAssertEqual(dataStoreService.models.count, 2)
        
        // Act
        await vm.loadModels()
        
        // Assert: models are loaded and sorted by name
        switch vm.modelsState {
        case .loaded(let models):
            XCTAssertEqual(models.map { $0.name }, ["Alpha", "Beta"])
        default:
            XCTFail("Expected loaded state")
        }
    }
    
    func test_loadModels_whenNoLocalModels_performsRemoteFetch_and_updatesState() async throws {
        // Arrange
        let dtoA = AIModelDTO(id: "a", slug: nil, name: "Alpha", description: nil, context_length: nil, pricing: nil)
        let dtoB = AIModelDTO(id: "b", slug: nil, name: "Beta", description: nil, context_length: nil, pricing: nil)
        aiModelService.modelsToReturn = [dtoB, dtoA]
        
        // Act
        await vm.loadModels()
        
        // Assert
        switch vm.modelsState {
        case .loaded(let models):
            XCTAssertEqual(models.map { $0.name }, ["Alpha", "Beta"])
        default:
            XCTFail("Expected loaded state")
        }
        
        XCTAssertFalse(vm.alertError)
    }
    
    func test_loadModels_whenRemoteFetchFails_andNoLocalModels_setsErrorState() async {
        // Arrange
        aiModelService.errorToThrow = NSError(domain: "test", code: 1)
        
        // Act
        await vm.loadModels()
        
        // Assert
        switch vm.modelsState {
        case .error(let message):
            XCTAssertTrue(message.contains("test") || !message.isEmpty)
        default:
            XCTFail("Expected error state when remote fetch fails and no local data")
        }
    }
    
    func test_loadModels_whenAlreadyLoading_doesNotTriggerSecondFetch() async {
        // Arrange
        aiModelService.delay = 1_000_000_000 // 1 sec
        
        // Act: two concurrent calls
        async let first: () = vm.loadModels()
        async let second: () = vm.loadModels()
        _ = await (first, second)
        
        // Assert
        XCTAssertEqual(aiModelService.fetchModelsCallCount, 1)
    }
    
    func test_refreshModels_whenRemoteFails_andHasExistingModels_keepsModels_and_showsAlert() async throws {
        // Arrange
        let dtoA = AIModelDTO(id: "a", slug: nil, name: "Alpha", description: nil, context_length: nil, pricing: nil)
        aiModelService.modelsToReturn = [dtoA]
        await vm.loadModels()
        
        // Make remote fail
        aiModelService.errorToThrow = NSError(domain: "network", code: -1)
        
        // Act
        await vm.refreshModels()
        
        // Assert
        XCTAssertTrue(vm.alertError)
        
        switch vm.modelsState {
        case .loaded(let models):
            XCTAssertEqual(models.count, 1)
        default:
            XCTFail("Expected loaded state with existing models")
        }
    }
    
    func test_loadModels_whenRemoteReturnsEmpty_setsEmptyState() async {
        // Arrange
        aiModelService.modelsToReturn = []
        
        // Act
        await vm.loadModels()
        
        // Assert
        switch vm.modelsState {
        case .empty:
            break // OK
        default:
            XCTFail("Expected empty state")
        }
    }
    
    func test_isModelFree_variousPricing_variants() async throws {
        // Arrange
        let dtoFree = AIModelDTO(id: "free", slug: nil, name: "FreeModel", description: nil, context_length: nil, pricing: ["small": "0", "large": "free", "extra": ""])
        let dtoPaid = AIModelDTO(id: "paid", slug: nil, name: "PaidModel", description: nil, context_length: nil, pricing: ["small": "0", "large": "0.5"])
        let dtoUnknown = AIModelDTO(id: "unk", slug: nil, name: "UnknownModel", description: nil, context_length: nil, pricing: nil)
        
        // Act
        let created = try await dataStoreService.replaceAllModels([dtoFree, dtoPaid, dtoUnknown])
        
        // Assert
        guard let freeModel = created.first(where: { $0.name == "FreeModel" }),
              let paidModel = created.first(where: { $0.name == "PaidModel" }),
              let unknownModel = created.first(where: { $0.name == "UnknownModel" })
        else {
            XCTFail("Models not created as expected")
            return
        }
        
        XCTAssertTrue(vm.isModelFree(freeModel))
        XCTAssertFalse(vm.isModelFree(paidModel))
        XCTAssertFalse(vm.isModelFree(unknownModel))
    }
    
    // MARK: - Pending summaries sync
    func test_syncPendingSummariesSilent_importsAndDeletesReturnedItems() async throws {
        // Arrange
        let pending = PendingSummaryDTO(
            cloudRecordID: CKRecord.ID(recordName: UUID().uuidString),
            id: UUID(),
            url: "https://example.com",
            text: "Test summary",
            category: "test",
            createdAt: Date()
        )
        cloudImportService.pendingSummariesToReturn = [pending]
        
        // Recreate VM to ensure clean sync state
        vm = HomeViewModel(
                coordinator: coordinator,
                dataStoreService: dataStoreService,
                aiModelService: aiModelService,
                cloudImportService: cloudImportService,
                appReviewService: appReviewService,
                appConfigService: appConfigService,
                preferencesService: preferencesService
            )
        
        // Act
        await vm.syncPendingSummariesSilent()
        
        // Assert
        XCTAssertTrue(dataStoreService.importSummaryCalled)
        XCTAssertTrue(cloudImportService.deletePendingSummariesCalled)
        XCTAssertEqual(cloudImportService.deletedItems.count, 1)
    }
    
    func test_syncPendingSummariesSilent_onlyRunsOnce() async {
        // Arrange
        let pending = PendingSummaryDTO(
            cloudRecordID: CKRecord.ID(recordName: UUID().uuidString),
            id: UUID(),
            url: "https://example.com",
            text: "Test summary",
            category: "test",
            createdAt: Date()
        )
        cloudImportService.pendingSummariesToReturn = [pending]
        
        // Act
        await vm.syncPendingSummariesSilent()
        await vm.syncPendingSummariesSilent() // second try
        
        // Assert
        XCTAssertEqual(cloudImportService.fetchPendingSummariesCallCount, 1)
    }
    
    func test_syncPendingSummariesSilent_whenNoPending_doesNothing() async {
        // Arrange
        cloudImportService.pendingSummariesToReturn = []
        
        // Act
        await vm.syncPendingSummariesSilent()
        
        // Assert
        XCTAssertFalse(dataStoreService.importSummaryCalled)
        XCTAssertFalse(cloudImportService.deletePendingSummariesCalled)
    }
    
    // MARK: - Check for updates
    func test_checkForUpdates_opensForceUpdateSheet_whenMinVersionIsHigher() async {
        // Arrange
        appConfigService.minVersionToReturn = "999.0"
        preferencesService.cachedMinReqVersion = "0.0"
        
        // Act
        await vm.checkForUpdates()
        
        // Assert
        XCTAssertTrue(coordinator.presentedSheets.contains(.update))
    }
    
    func test_checkForUpdates_whenNetworkFails_usesCachedVersion() async {
        // Arrange
        preferencesService.cachedMinReqVersion = "999.0"
        appConfigService.errorToThrow = NSError(domain: "network", code: -1)
        
        // Act
        await vm.checkForUpdates()
        
        // Assert
        XCTAssertTrue(coordinator.presentedSheets.contains(.update))
    }
    
    func test_checkForUpdates_whenAppIsUpToDate_doesNotShowSheet() async {
        // Arrange
        appConfigService.minVersionToReturn = "0.0"
        
        // Act
        await vm.checkForUpdates()
        
        // Assert
        XCTAssertFalse(coordinator.presentedSheets.contains(.update))
    }
    
    // MARK: - App review
    func test_openAISummaries_triggersAppReview_whenCounterHitsThreshold() {
        // Arrange
        preferencesService.summariesOpenCount = 15
        
        // Act
        vm.openAISummaries()
        
        // Assert
        XCTAssertTrue(appReviewService.requestAppReviewCalled)
        XCTAssertEqual(coordinator.pushedRoutes.last, .summaries)
    }
}
