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
    @StateObject private var coordinator = AppCoordinator()
    @StateObject private var themeService = ThemeService.shared
    private let modelContainer: ModelContainer = {
        let schema = Schema([AIModel.self, AIModelCache.self, Summary.self])
        let config = ModelConfiguration(schema: schema, cloudKitDatabase: .private("iCloud.com.drab.syver"))
        
        do {
            return try ModelContainer(for: schema, configurations: config)
        } catch { fatalError(error.localizedDescription) }
    }()
    
    var body: some Scene {
        WindowGroup {
            RootView(coordinator: coordinator)
                .modelContainer(modelContainer)
                .preferredColorScheme(themeService.selectedScheme)
        }
    }
}
