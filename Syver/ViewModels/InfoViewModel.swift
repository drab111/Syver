//
//  InfoViewModel.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

@MainActor
final class InfoViewModel: ObservableObject {
    // MARK: - Dependencies
    private weak var coordinator: AppCoordinating?
    
    init(coordinator: AppCoordinating) {
        self.coordinator = coordinator
    }
    
    // MARK: - External links (Safari Sheet)
    func openSupportHub() {
        guard let url = URL(string: "https://flowt-support.notion.site/Flowt-Support-28a268ff3eaa80cbaf54c1141a6fd01f") else { return }
        coordinator?.presentSheet(.safari(url))
    }
    
    func openPrivacyPolicy() {
        guard let url = URL(string: "https://flowt-support.notion.site/Flowt-27e268ff3eaa80ccbdffe9b63c1041ca") else { return }
        coordinator?.presentSheet(.safari(url))
    }
    
    func openTermsOfService() {
        guard let url = URL(string: "https://flowt-support.notion.site/Flowt-27e268ff3eaa8019bc63deeb543e4f91") else { return }
        coordinator?.presentSheet(.safari(url))
    }
    
    // MARK: - Navigation actions
    func goBack() { coordinator?.pop() }
    
    func openOverview() { coordinator?.push(.overview) }
}
