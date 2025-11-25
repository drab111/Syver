//
//  RootView.swift
//  Syver
//
//  Created by Wiktor Drab on 20/11/2025.
//

import SwiftUI

struct RootView: View {
    @ObservedObject var coordinator: AppCoordinator
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            coordinator.makeHomeView()
                .navigationDestination(for: Route.self) { route in
                    switch route {
                    case .setup:
                        coordinator.makeSetupView()
                    default: EmptyView()
                    }
                }
        }
        .task {
            let factory = ViewModelFactory(modelContext: modelContext)
            coordinator.configure(vmFactory: factory)
        }
        // sheets (to na przyszlosc)
        .sheet(item: $coordinator.activeSheet, content: { sheet in
            switch sheet {
                default: EmptyView()
            }
        })
    }
}
