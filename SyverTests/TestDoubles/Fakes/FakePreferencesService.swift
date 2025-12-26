//
//  FakePreferencesService.swift
//  Syver
//
//  Created by Wiktor Drab on 22/12/2025.
//

@testable import Syver

final class FakePreferencesService: PreferencesServiceProtocol {
    // MARK: - Properties (in-memory storage)
    var hasAcceptedTerms: Bool = false
    var summariesOpenCount: Int = 0
    var selectedModel: String = "—"
    var selectedModelID: String = "—"
    var autoScrollEnabled: Bool = false
    var scrollSpeed: Double = 0.6
    var contentBlockerEnabled: Bool = false
    var cookieClickerEnabled: Bool = false
    var cookieClickerAction: CookieAction = .priorityReject
    var cookieClickerCounter: Int = 0
    var openRouterAPIKey: String = ""
    var cachedMinReqVersion: String = "0.0"
}
