//
//  AppCoordinator.swift
//  Syver
//
//  Created by Wiktor Drab on 20/11/2025.
//

import SwiftUI

@MainActor
protocol AppCoordinating: AnyObject { /// AnyObject aby wymusić typ referencyjny i aby VMy mogły trzymać weak do AppCoordinating
    func start()
    func push(_ route: Route)
    func presentSheet(_ sheet: Sheet)
    func dismissSheet()
    func pop()
    func popToRoot()
}

@MainActor
final class AppCoordinator: ObservableObject, AppCoordinating {
    @Published var path = NavigationPath()
    @Published var activeSheet: Sheet? = nil
    
    private class Weak { // weak wrapper to avoid retain cycles
        weak var value: AppCoordinating?
        init(_ value: AppCoordinating) { self.value = value }
    }
    private var childCoordinators: [Weak] = []
    
    // MARK: - ViewModels
    private var homeVM: HomeViewModel?
    private var setupVM: SetupViewModel?
    private var vmFactory: ViewModelFactory?
    
    // MARK: - Init (RootView convey factory with context)
    func configure(vmFactory: ViewModelFactory) {
        guard self.vmFactory == nil else { return }
        self.vmFactory = vmFactory
        self.homeVM = vmFactory.makeHomeViewModel(coordinator: self)
        self.setupVM = vmFactory.makeSetupViewModel(coordinator: self)
        start()
    }
    
    // MARK: - Child Coordinators
    
    func addChild(_ child: AppCoordinating) {
        childCoordinators.append(Weak(child))
        cleanupChildren()
    }

    private func cleanupChildren() {
        childCoordinators.removeAll { $0.value == nil }
    }
    
    // MARK: - Coordinating
    
    func start() {
        path = NavigationPath()
    }
    
    // nawigacja deklaratywnie przez path
    func push(_ route: Route) {
        path.append(route)
    }
    
    func pop() {
        if !path.isEmpty { path.removeLast() }
    }
    
    func popToRoot() {
        path = NavigationPath()
    }
    
    // prosty modal mechanizm (możesz użyć .sheet(isPresented:) w widoku)
    func presentSheet(_ sheet: Sheet) {
        activeSheet = sheet
    }
    func dismissSheet() {
        activeSheet = nil
    }
    
    @ViewBuilder
    func makeHomeView() -> some View {
        if let homeVM = homeVM {
            HomeView(homeVM: homeVM)
        } else { ProgressView() }
    }
    
    @ViewBuilder
    func makeSetupView() -> some View {
        if let setupVM = setupVM {
            SetupView(viewModel: setupVM)
        } else { ProgressView() }
    }
    
    /*
     
     // przykładowy flow: start profile flow (może zwracać wynik)
     func startProfileFlow(userID: String) async -> Bool {
     // możesz uruchomić childCoordinator i oczekiwać rezultatu
     let child = ProfileCoordinator(parent: self, userID: userID)
     childCoordinators.append(child)
     child.start()
     // przykładowy wynik (synchronizacja, async/await)
     let result = await child.waitForCompletion()
     // usuń child
     childCoordinators.removeAll { $0 === child }
     return result
     }
     */
}
