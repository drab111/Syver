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
    
    // MARK: - ViewModels
    private var homeVM: HomeViewModel?
    private var infoVM: InfoViewModel?
    private var settingsVM: SettingsViewModel?
    private var overviewVM: OverviewViewModel?
    private var setupVM: SetupViewModel?
    private var autoscrollVM: AutoScrollViewModel?
    private var blockerVM: ContentBlockerViewModel?
    private var clickerVM: CookieClickerViewModel?
    private var summariesVM: SummariesViewModel?
    private var aboutVM: ORAboutViewModel?
    private var apiVM: ORAPIKeyViewModel?
    private var modelVM: ORModelSelectionViewModel?
    
    private var vmFactory: ViewModelFactory?
    
    // MARK: - Init (RootView convey factory with context)
    func configure(vmFactory: ViewModelFactory) {
        guard self.vmFactory == nil else { return }
        
        self.vmFactory = vmFactory
        self.homeVM = vmFactory.makeHomeViewModel(coordinator: self)
        self.infoVM = vmFactory.makeInfoViewModel(coordinator: self)
        self.settingsVM = vmFactory.makeSettingsViewModel(coordinator: self)
        self.overviewVM = vmFactory.makeOverviewViewModel(coordinator: self)
        self.setupVM = vmFactory.makeSetupViewModel(coordinator: self)
        self.autoscrollVM = vmFactory.makeAutoScrollViewModel(coordinator: self)
        self.blockerVM = vmFactory.makeContentBlockerViewModel(coordinator: self)
        self.clickerVM = vmFactory.makeCookieClickerViewModel(coordinator: self)
        self.summariesVM = vmFactory.makeSummariesViewModel(coordinator: self)
        self.aboutVM = vmFactory.makeORAboutViewModel(coordinator: self)
        self.apiVM = vmFactory.makeORAPIKeyViewModel(coordinator: self)
        self.modelVM = vmFactory.makeORModelSelectionViewModel(coordinator: self)
        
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
            if let homeVM = homeVM {
                HomeView(homeVM: homeVM)
            } else { ProgressView() }
            
        case .info:
            if let infoVM = infoVM {
                InfoView(infoVM: infoVM)
            } else { ProgressView() }
            
        case .settings:
            if let settingsVM = settingsVM {
                SettingsView(settingsVM: settingsVM)
            } else { ProgressView() }
            
        case .overview:
            if let overviewVM = overviewVM {
                OverviewView(overviewVM: overviewVM)
            } else { ProgressView() }
            
        case .setup:
            if let setupVM = setupVM {
                SetupView(setupVM: setupVM)
            } else { ProgressView() }
            
        case .autoscroll:
            if let autoscrollVM = autoscrollVM {
                AutoScrollView(autoscrollVM: autoscrollVM)
            } else { ProgressView() }
            
        case .blocker:
            if let blockerVM = blockerVM {
                ContentBlockerView(blockerVM: blockerVM)
            } else { ProgressView() }
            
        case .clicker:
            if let clickerVM = clickerVM {
                CookieClickerView(clickerVM: clickerVM)
            } else { ProgressView() }
            
        case .summaries:
            if let summariesVM = summariesVM {
                SummariesView(summariesVM: summariesVM)
            } else { ProgressView() }
            
        case .details(let summary): // VM must have its state reset here because each summary is different
            if let vmFactory {
                let detailsVM = vmFactory.makeSummaryDetailViewModel(summary: summary, coordinator: self)
                SummaryDetailView(detailsVM: detailsVM)
            } else { ProgressView() }
            
        case .orabout:
            if let aboutVM = aboutVM {
                ORAboutView(aboutVM: aboutVM)
            } else { ProgressView() }
            
        case .orapi:
            if let apiVM = apiVM {
                ORAPIKeyView(apiVM: apiVM)
            } else { ProgressView() }
            
        case .ormodel:
            if let modelVM = modelVM {
                ORModelSelectionView(modelVM: modelVM)
            } else { ProgressView() }
        }
    }
}
