//
//  ViewModelFactory.swift
//  Syver
//
//  Created by Wiktor Drab on 20/11/2025.
//

import Foundation

final class ViewModelFactory {
    /*let service: ServiceProtocol

    init(service: ServiceProtocol) {
        self.service = service
    }*/
    
    @MainActor
    func makeHomeViewModel(coordinator: AppCoordinating) -> HomeViewModel {
        HomeViewModel(coordinator: coordinator/*, summariesService: services.summariesService*/, modelsFetcher: { return 0 })
    }
    
    @MainActor
    func makeSetupViewModel(coordinator: AppCoordinating) -> SetupViewModel {
        SetupViewModel(coordinator: coordinator/*, summariesService: services.summariesService*/)
    }
}
