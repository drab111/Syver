//
//  PreferencesService.swift
//  Syver
//
//  Created by Wiktor Drab on 29/11/2025.
//

import SwiftUI

protocol PreferencesServiceProtocol: AnyObject { // protocol will always be implemented by class
    var selectedModel: String { get set }
    var autoScrollEnabled: Bool { get set }
    var scrollSpeed: Double { get set }
    var cookieClickerEnabled: Bool { get set }
    var contentBlockerEnabled: Bool { get set }
    var hasAcceptedTerms: Bool { get set }
}

final class PreferencesService: ObservableObject, PreferencesServiceProtocol {
    
    // MARK: - Configuration
    
    private static let suiteName = "group.com.drab.syver"
    private static let store = UserDefaults(suiteName: suiteName)
    
    // MARK: - App Storage Properties
    
    @AppStorage("selectedModel", store: store)
    var selectedModel: String = "—"
    
    @AppStorage("autoScrollEnabled", store: store)
    var autoScrollEnabled: Bool = false
    
    @AppStorage("scrollSpeed", store: store)
    var scrollSpeed: Double = 0.6
    
    @AppStorage("cookieClickerEnabled", store: store)
    var cookieClickerEnabled: Bool = false
    
    @AppStorage("contentBlockerEnabled", store: store)
    var contentBlockerEnabled: Bool = false
    
    @AppStorage("hasAcceptedTerms", store: store)
    var hasAcceptedTerms: Bool = false
}
