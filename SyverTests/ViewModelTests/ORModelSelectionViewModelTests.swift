//
//  ORModelSelectionViewModelTests.swift
//  Syver
//
//  Created by Wiktor Drab on 24/12/2025.
//

import XCTest
@testable import Syver

@MainActor
final class ORModelSelectionViewModelTests: XCTestCase {
    private var vm: ORModelSelectionViewModel!
    
    private var coordinator: SpyCoordinator!
    private var dataStoreService: MockDataStoreService!
    private var aiModelService: MockAIModelService!
    private var preferencesService: MockPreferencesService!
    
    override func setUp() {
        super.setUp()
        coordinator = SpyCoordinator()
        dataStoreService = MockDataStoreService()
        aiModelService = MockAIModelService()
        preferencesService = MockPreferencesService()
        
        vm = ORModelSelectionViewModel(
            coordinator: coordinator,
            dataStoreService: dataStoreService,
            aiModelService: aiModelService,
            preferencesService: preferencesService
        )
    }
    
    override func tearDown() {
        vm = nil
        coordinator = nil
        dataStoreService = nil
        aiModelService = nil
        preferencesService = nil
        super.tearDown()
    }
    
    // MARK: - Loading Logic
    func test_loadModels_whenLocalCacheExists_loadsImmediately() async throws {
        // Arrange
        let dtoA = AIModelDTO(id: "a", slug: nil, name: "Alpha", description: nil, context_length: nil, pricing: nil)
        _ = try await dataStoreService.replaceAllModels([dtoA])
        
        // Act
        await vm.loadModels()
        
        // Assert
        switch vm.viewState {
        case .loaded(let models):
            XCTAssertEqual(models.count, 1)
            XCTAssertEqual(models.first?.name, "Alpha")
        default:
            XCTFail("Expected loaded state")
        }
        
        // Should not fetch remote if local exists
        XCTAssertEqual(aiModelService.fetchModelsCallCount, 0)
    }
    
    func test_loadModels_whenNoLocalModels_fetchesRemoteAndEndsInEmptyState() async throws {
        // Arrange
        _ = try await dataStoreService.replaceAllModels([])
        
        // Act
        await vm.loadModels()
        
        // Assert
        switch vm.viewState {
        case .empty:
            XCTAssertEqual(aiModelService.fetchModelsCallCount, 1)
        default:
            XCTFail("Expected empty state")
        }
    }
    
    func test_refreshModels_whenRemoteFails_andHasLocalModels_showsAlert_butKeepsData() async throws {
        // Arrange
        let dtoA = AIModelDTO(id: "a", slug: nil, name: "Alpha", description: nil, context_length: nil, pricing: nil)
        aiModelService.modelsToReturn = [dtoA]
        await vm.loadModels()
        aiModelService.errorToThrow = NSError(domain: "network", code: -1)
        
        // Act
        await vm.refreshModels()
        
        // Assert
        XCTAssertTrue(vm.alertError)
        
        switch vm.viewState {
        case .loaded(let models):
            XCTAssertEqual(models.count, 1) // should still show existing models
        default:
            XCTFail("Should stay in loaded state")
        }
    }

    func test_loadModels_whenRemoteFails_andNoLocalModels_setsErrorState() async {
        // Arrange
        aiModelService.errorToThrow = NSError(domain: "test", code: 1, userInfo: [NSLocalizedDescriptionKey: "No internet"])
        
        // Act
        await vm.loadModels()
        
        // Assert
        if case .error(let msg) = vm.viewState {
            XCTAssertTrue(msg.contains("No internet"))
        } else {
            XCTFail("Expected error state because there was no cache")
        }
    }
    
    func test_loadModels_preventsConcurrentCalls() async {
        // Arrange
        aiModelService.delay = 1_000_000_000 // 1 sec
        
        // Act
        async let first: () = vm.loadModels()
        async let second: () = vm.loadModels()
        _ = await (first, second)
        
        // Assert
        XCTAssertEqual(aiModelService.fetchModelsCallCount, 1)
    }
    
    func test_loadModels_doesNotFetchTwiceIfAlreadyLoaded() async {
        // Arrange
        let dtoA = AIModelDTO(id: "a", slug: nil, name: "Alpha", description: nil, context_length: nil, pricing: nil)
        aiModelService.modelsToReturn = [dtoA]
        
        // Act
        await vm.loadModels() // first load
        await vm.loadModels() // second load
        
        // Assert: should skip network fetch if already loaded
        XCTAssertEqual(aiModelService.fetchModelsCallCount, 1)
    }

    func test_refreshModels_alwaysFetchesRemote() async {
        // Act
        await vm.refreshModels()
        await vm.refreshModels()
        
        // Assert: refresh should always ignore isLoaded flag
        XCTAssertEqual(aiModelService.fetchModelsCallCount, 2)
    }
    
    func test_loadModels_alwaysSortsByName() async throws {
        // Arrange
        let dtoB = AIModelDTO(id: "b", slug: nil, name: "Beta", description: nil, context_length: nil, pricing: nil)
        let dtoA = AIModelDTO(id: "a", slug: nil, name: "Alpha", description: nil, context_length: nil, pricing: nil)
        aiModelService.modelsToReturn = [dtoB, dtoA]
        
        // Act
        await vm.loadModels()
        
        // Assert
        switch vm.viewState {
        case .loaded(let models):
            XCTAssertEqual(models.map { $0.name }, ["Alpha", "Beta"])
        default:
            XCTFail("Expected loaded state")
        }
    }
    
    // MARK: - Filtering Logic
    func test_filtering_searchText_matchesNameAndID() async throws {
        // Arrange
        let dtoA = AIModelDTO(id: "alpha", slug: nil, name: "Alpha", description: nil, context_length: nil, pricing: nil)
        let dtoB = AIModelDTO(id: "beta", slug: nil, name: "Beta", description: nil, context_length: nil, pricing: nil)
        aiModelService.modelsToReturn = [dtoA, dtoB]
        await vm.loadModels()
        
        // Act & Assert 1: search by name
        vm.searchText = "Alpha"
        XCTAssertEqual(vm.filteredModels.count, 1)
        
        // Act & Assert 2: search by ID
        vm.searchText = "b"
        XCTAssertEqual(vm.filteredModels.count, 1)
        
        // Act & Assert 3: empty search
        vm.searchText = ""
        XCTAssertEqual(vm.filteredModels.count, 2)
    }
    
    func test_filtering_showFreeOnly_filtersCorrectly() async throws {
        // Arrange
        let free = AIModelDTO(id: "f", slug: nil, name: "Free", description: nil, context_length: 100, pricing: ["prompt": "0"])
        let paid = AIModelDTO(id: "p", slug: nil, name: "Paid", description: nil, context_length: 100, pricing: ["prompt": "0.1"])
        aiModelService.modelsToReturn = [free, paid]
        await vm.loadModels()
        
        // Act
        vm.showFreeOnly = true
        
        // Assert
        XCTAssertEqual(vm.filteredModels.count, 1)
        XCTAssertEqual(vm.filteredModels.first?.name, "Free")
    }
    
    func test_filtering_minContextLength_filtersCorrectly() async throws {
        // Arrange
        let short = AIModelDTO(id: "s", slug: nil, name: "Short", description: nil, context_length: 4000, pricing: nil)
        let long = AIModelDTO(id: "l", slug: nil, name: "Long", description: nil, context_length: 128000, pricing: nil)
        aiModelService.modelsToReturn = [short, long]
        await vm.loadModels()
        
        // Act
        vm.minContextLength = 32000
        
        // Assert
        XCTAssertEqual(vm.filteredModels.count, 1)
        XCTAssertEqual(vm.filteredModels.first?.name, "Long")
    }
    
    func test_filtering_resultsInEmptyFilteredModels_whenNoMatch() async {
        // Arrange
        let dtoA = AIModelDTO(id: "a", slug: nil, name: "Alpha", description: nil, context_length: nil, pricing: nil)
        aiModelService.modelsToReturn = [dtoA]
        await vm.loadModels()
        
        // Act
        vm.searchText = "NonExistent"
        
        // Assert
        XCTAssertTrue(vm.filteredModels.isEmpty)
    }
    
    // MARK: - Selection Logic
    func test_selectModel_updatesPreferencesAndState() throws {
        // Arrange
        let model = AIModel(id: "gpt-4", name: "GPT 4", details: nil, contextLength: 8000, pricing: nil)
        
        // Act: select
        vm.selectModel(model)
        
        // Assert: select
        XCTAssertEqual(vm.selectedModelName, "GPT 4")
        XCTAssertEqual(preferencesService.selectedModel, "GPT 4")
        XCTAssertEqual(preferencesService.selectedModelID, "gpt-4")
        
        // Act: deselect (tap the same model)
        vm.selectModel(model)
        
        // Assert: deselect
        XCTAssertEqual(vm.selectedModelName, "—")
        XCTAssertEqual(preferencesService.selectedModelID, "—")
    }
    
    // MARK: - Present sheet
    func test_openOpenRouterModelSheet_presentsCorrectSheet() {
        // Arrange
        let model = AIModel(id: "test", name: "Test", details: nil, contextLength: 0, pricing: nil)
        
        // Act
        vm.openOpenRouterModelSheet(model: model)
        
        // Assert
        XCTAssertTrue(coordinator.presentedSheets.contains(.ormodel(model)))
    }
}
