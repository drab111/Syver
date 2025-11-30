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
            coordinator.makeView(.home)
                .navigationDestination(for: Route.self) { route in
                    coordinator.makeView(route)
                }
        }
        .sheet(item: $coordinator.activeSheet, content: { sheet in
            switch sheet {
            case .safari(let url):
                SafariSheet(url: url)
            case .ormodel(let model):
                ORModelSheet(model: model)
                    .presentationDetents([.height(180), .medium, .large])
                    .presentationDragIndicator(.visible)
            }
        })
        .task {
            let factory = ViewModelFactory(modelContext: modelContext)
            coordinator.configure(vmFactory: factory)
        }
    }
}
