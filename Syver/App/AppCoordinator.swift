//
//  AppCoordinator.swift
//  Syver
//
//  Created by Wiktor Drab on 20/11/2025.
//

import SwiftUI

@MainActor
protocol AppCoordinating: AnyObject { // AnyObject to enforce a reference-type requirement and allow the VMs to hold weak references to AppCoordinating
    func start()
    func push(_ route: Route)
    func presentSheet(_ sheet: Sheet)
    func pop()
    func popToRoot()
}

@MainActor
final class AppCoordinator: ObservableObject, AppCoordinating {
    // MARK: - Coordination Properties
    @Published var path = NavigationPath()
    @Published var activeSheet: Sheet? = nil
    
    private class Weak { // weak wrapper to avoid retain cycles
        weak var value: AppCoordinating?
        init(_ value: AppCoordinating) { self.value = value }
    }
    private var childCoordinators: [Weak] = [] // for future use
    
    private let vmFactory: ViewModelFactory
    
    // MARK: - ViewModels
    private lazy var homeVM = vmFactory.makeHomeViewModel(coordinator: self)
    private lazy var infoVM = vmFactory.makeInfoViewModel(coordinator: self)
    private lazy var settingsVM = vmFactory.makeSettingsViewModel(coordinator: self)
    private lazy var overviewVM = vmFactory.makeOverviewViewModel(coordinator: self)
    private lazy var setupVM = vmFactory.makeSetupViewModel(coordinator: self)
    private lazy var autoscrollVM = vmFactory.makeAutoScrollViewModel(coordinator: self)
    private lazy var blockerVM = vmFactory.makeContentBlockerViewModel(coordinator: self)
    private lazy var clickerVM = vmFactory.makeCookieClickerViewModel(coordinator: self)
    private lazy var summariesVM = vmFactory.makeSummariesViewModel(coordinator: self)
    private lazy var aboutVM = vmFactory.makeORAboutViewModel(coordinator: self)
    private lazy var apiVM = vmFactory.makeORAPIKeyViewModel(coordinator: self)
    private lazy var modelVM = vmFactory.makeORModelSelectionViewModel(coordinator: self)
    
    // MARK: - Init
    init(vmFactory: ViewModelFactory) {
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
    
    // MARK: - Coordination Actions
    func start() { path = NavigationPath() }
    
    func push(_ route: Route) { path.append(route) }
    
    func pop() { if !path.isEmpty { path.removeLast() } }
    
    func popToRoot() { path = NavigationPath() }
    
    func presentSheet(_ sheet: Sheet) { activeSheet = sheet }
    
    @ViewBuilder
    func makeView(_ route: Route) -> some View {
        switch route {
        case .home:
            HomeView(homeVM: homeVM)
            
        case .info:
            InfoView(infoVM: infoVM)
            
        case .settings:
            SettingsView(settingsVM: settingsVM)
            
        case .overview:
            OverviewView(overviewVM: overviewVM)
            
        case .setup:
            SetupView(setupVM: setupVM)
            
        case .autoscroll:
            AutoScrollView(autoscrollVM: autoscrollVM)
            
        case .blocker:
            ContentBlockerView(blockerVM: blockerVM)
            
        case .clicker:
            CookieClickerView(clickerVM: clickerVM)
            
        case .summaries:
            SummariesView(summariesVM: summariesVM)
            
        case .details(let summary): // VM must have its state reset here because each summary is different
            let detailsVM = vmFactory.makeSummaryDetailViewModel(summary: summary, coordinator: self)
            SummaryDetailView(detailsVM: detailsVM)
            
        case .orabout:
            ORAboutView(aboutVM: aboutVM)
            
        case .orapi:
            ORAPIKeyView(apiVM: apiVM)
            
        case .ormodel:
            ORModelSelectionView(modelVM: modelVM)
        }
    }
}

// Minimal AppCoordinating implementation used only for SwiftUI previews
@MainActor
final class PreviewCoordinator: AppCoordinating {
    func start() {}
    func push(_ route: Route) {}
    func presentSheet(_ sheet: Sheet) {}
    func pop() {}
    func popToRoot() {}
}
