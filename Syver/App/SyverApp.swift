//
//  SyverApp.swift
//  Syver
//
//  Created by Wiktor Drab on 20/11/2025.
//

import SwiftData
import SwiftUI

@main
struct SyverApp: App {
    @StateObject private var themeService: ThemeService
    @StateObject private var coordinator: AppCoordinator
    private let modelContainer: ModelContainer
    
    init() {
        let schema = Schema([AIModel.self, AIModelCache.self, Summary.self])
        let config = ModelConfiguration(schema: schema, cloudKitDatabase: .private("iCloud.com.drab.syver"))
        
        do {
            modelContainer = try ModelContainer(for: schema, configurations: config)
        } catch { fatalError(error.localizedDescription) }
        
        let themeService = ThemeService()
        _themeService = StateObject(wrappedValue: themeService)
        
        let factory = ViewModelFactory(modelContext: modelContainer.mainContext, themeService: themeService)
        _coordinator = StateObject(wrappedValue: AppCoordinator(vmFactory: factory))
    }
    
    var body: some Scene {
        WindowGroup {
            RootView(coordinator: coordinator)
                .preferredColorScheme(themeService.selectedScheme)
        }
    }
}
