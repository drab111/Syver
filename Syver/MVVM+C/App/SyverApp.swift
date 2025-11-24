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
    
    var body: some Scene {
        WindowGroup {
            RootView(coordinator: coordinator)
                .modelContainer(for: [AIModel.self, AIModelCache.self, Summary.self])
                //.environmentObject(coordinator) // ewentualnie na potem aby mieć coordinator globalnie
                .preferredColorScheme(themeService.selectedScheme)
        }
    }
}
