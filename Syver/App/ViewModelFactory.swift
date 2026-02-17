//
//  ViewModelFactory.swift
//  Syver
//
//  Created by Wiktor Drab on 20/11/2025.
//

import Foundation
import SwiftData

@MainActor
final class ViewModelFactory {
    private let modelContext: ModelContext
    private let themeService: ThemeServiceProtocol
    private let dataStoreService: DataStoreServiceProtocol
    private let aiModelService: AIModelServiceProtocol
    private let preferencesService: PreferencesServiceProtocol
    private let appReviewService: AppReviewServiceProtocol
    private let cloudAvailabilityService: CloudAvailabilityServiceProtocol
    private let cloudImportService: CloudImportServiceProtocol
    private let appConfigService: AppConfigServiceProtocol
    
    init(modelContext: ModelContext, themeService: ThemeServiceProtocol) {
        let apiClient = APIClient()
        self.modelContext = modelContext
        self.themeService = themeService
        self.dataStoreService = DataStoreService(context: modelContext)
        self.aiModelService = AIModelService(apiClient: apiClient)
        self.preferencesService = PreferencesService()
        self.appReviewService = AppReviewService()
        self.cloudAvailabilityService = CloudAvailabilityService()
        self.cloudImportService = CloudImportService()
        self.appConfigService = AppConfigService(apiClient: apiClient)
    }
    
    func makeHomeViewModel(coordinator: AppCoordinating) -> HomeViewModel {
        HomeViewModel(
            coordinator: coordinator,
            dataStoreService: dataStoreService,
            aiModelService: aiModelService,
            cloudImportService: cloudImportService,
            appReviewService: appReviewService,
            appConfigService: appConfigService,
            preferencesService: preferencesService
        )
    }
    
    func makeInfoViewModel(coordinator: AppCoordinating) -> InfoViewModel {
        InfoViewModel(coordinator: coordinator)
    }
    
    func makeSettingsViewModel(coordinator: AppCoordinating) -> SettingsViewModel {
        SettingsViewModel(coordinator: coordinator, preferencesService: preferencesService, themeService: themeService)
    }
    
    func makeOverviewViewModel(coordinator: AppCoordinating) -> OverviewViewModel {
        OverviewViewModel(coordinator: coordinator)
    }
    
    func makeSetupViewModel(coordinator: AppCoordinating) -> SetupViewModel {
        SetupViewModel(coordinator: coordinator)
    }
    
    func makeAutoScrollViewModel(coordinator: AppCoordinating) -> AutoScrollViewModel {
        AutoScrollViewModel(coordinator: coordinator, preferencesService: preferencesService)
    }
    
    func makeContentBlockerViewModel(coordinator: AppCoordinating) -> ContentBlockerViewModel {
        ContentBlockerViewModel(coordinator: coordinator, preferencesService: preferencesService)
    }
    
    func makeCookieClickerViewModel(coordinator: AppCoordinating) -> CookieClickerViewModel {
        CookieClickerViewModel(coordinator: coordinator, preferencesService: preferencesService)
    }
    
    func makeSummariesViewModel(coordinator: AppCoordinating) -> SummariesViewModel {
        SummariesViewModel(
            coordinator: coordinator,
            dataStoreService: dataStoreService,
            cloudAvailabilityService: cloudAvailabilityService,
            cloudImportService: cloudImportService
        )
    }
    
    func makeSummaryDetailViewModel(summary: Summary, coordinator: AppCoordinating) -> SummaryDetailViewModel {
        SummaryDetailViewModel(coordinator: coordinator, summary: summary, dataStoreService: dataStoreService)
    }
    
    func makeORAboutViewModel(coordinator: AppCoordinating) -> ORAboutViewModel {
        ORAboutViewModel(coordinator: coordinator)
    }
    
    func makeORAPIKeyViewModel(coordinator: AppCoordinating) -> ORAPIKeyViewModel {
        ORAPIKeyViewModel(coordinator: coordinator, preferencesService: preferencesService)
    }
    
    func makeORModelSelectionViewModel(coordinator: AppCoordinating) -> ORModelSelectionViewModel {
        ORModelSelectionViewModel(
            coordinator: coordinator,
            dataStoreService: dataStoreService,
            aiModelService: aiModelService,
            preferencesService: preferencesService
        )
    }
}
