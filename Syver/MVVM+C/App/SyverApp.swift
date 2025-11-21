//
//  SyverApp.swift
//  Syver
//
//  Created by Wiktor Drab on 20/11/2025.
//

import SwiftUI

@main
struct SyverApp: App {
    @StateObject private var coordinator = AppCoordinator()
    
    var body: some Scene {
        WindowGroup {
            RootView(coordinator: coordinator)
                //.environmentObject(coordinator) // ewentualnie na potem aby mieć coordinator globalnie
        }
    }
}
