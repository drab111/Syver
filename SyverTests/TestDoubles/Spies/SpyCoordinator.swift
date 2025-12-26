//
//  SpyCoordinator.swift
//  Syver
//
//  Created by Wiktor Drab on 23/12/2025.
//

@testable import Syver

final class SpyCoordinator: AppCoordinating {
    private(set) var pushedRoutes: [Route] = []
    private(set) var presentedSheets: [Sheet] = []
    private(set) var popCalled = false
    
    func start() {}
    
    func push(_ route: Route) { pushedRoutes.append(route) }
    
    func pop() { popCalled = true }
    
    func popToRoot() { pushedRoutes = [] }
    
    func presentSheet(_ sheet: Sheet) {
        presentedSheets.append(sheet)
    }
}
