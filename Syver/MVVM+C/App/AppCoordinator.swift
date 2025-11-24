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
    private let vmFactory: ViewModelFactory
    
    private lazy var homeVM: HomeViewModel = {
        ViewModelFactory().makeHomeViewModel(coordinator: self)
    }()
    
    private lazy var setupVM: SetupViewModel = {
        ViewModelFactory().makeSetupViewModel(coordinator: self)
    }()
    
    // MARK: - Init
    
    init(vmFactory: ViewModelFactory = ViewModelFactory()) {
        self.vmFactory = vmFactory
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
    
    // MARK: - AppCoordinating
    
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
    
    func makeHomeView() -> some View {
        return HomeView(viewModel: self.homeVM) // dlaczego self?
    }
    
    func makeSetupView() -> some View {
        return SetupView(viewModel: setupVM)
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
