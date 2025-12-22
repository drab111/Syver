//
//  PreferencesService.swift
//  Syver
//
//  Created by Wiktor Drab on 29/11/2025.
//

import SafariServices
import SwiftUI

protocol PreferencesServiceProtocol: AnyObject { // protocol will always be implemented by class
    var hasAcceptedTerms: Bool { get set }
    var summariesOpenCount: Int { get set }
    var selectedModel: String { get set }
    var selectedModelID: String { get set }
    var autoScrollEnabled: Bool { get set }
    var scrollSpeed: Double { get set }
    var contentBlockerEnabled: Bool { get set }
    var cookieClickerEnabled: Bool { get set }
    var cookieClickerAction: CookieAction { get set }
    var cookieClickerCounter: Int { get set }
    var openRouterAPIKey: String { get set }
    var cachedMinReqVersion: String { get set }
}

final class PreferencesService: ObservableObject, PreferencesServiceProtocol {
    // MARK: - Configuration
    private static let suiteName = "group.com.drab.syver"
    private static let store = UserDefaults(suiteName: suiteName)
    
    // MARK: - App Storage Properties
    @AppStorage("hasAcceptedTerms", store: store)
    var hasAcceptedTerms: Bool = false
    
    @AppStorage("summariesOpenCount", store: store)
    var summariesOpenCount: Int = 0
    
    @AppStorage("selectedModel", store: store)
    var selectedModel: String = "—"
    
    @AppStorage("selectedModelID", store: store)
    var selectedModelID: String = "—"
    
    @AppStorage("autoScrollEnabled", store: store)
    var autoScrollEnabled: Bool = false
    
    @AppStorage("scrollSpeed", store: store)
    var scrollSpeed: Double = 0.6
    
    @AppStorage("contentBlockerEnabled", store: store)
    var contentBlockerEnabled: Bool = false {
        didSet { SFContentBlockerManager.reloadContentBlocker(withIdentifier: "com.drab.syver.ContentBlocker") }
    }
    
    @AppStorage("cookieClickerEnabled", store: store)
    var cookieClickerEnabled: Bool = false
    
    // Private variable for storing the Enum RawValue (String)
    @AppStorage("cookieClickerActionRaw", store: store)
    private var cookieClickerActionRaw: String = CookieAction.priorityReject.rawValue
    
    // Public variable for handling the Enum type
    var cookieClickerAction: CookieAction {
        get { return CookieAction(rawValue: cookieClickerActionRaw) ?? .priorityReject }
        set { cookieClickerActionRaw = newValue.rawValue }
    }
    
    @AppStorage("cookieClickerCounter", store: store)
    var cookieClickerCounter: Int = 0
    
    @AppStorage("openRouterAPIKey", store: store)
    var openRouterAPIKey: String = ""
    
    @AppStorage("cachedMinReqVersion", store: store)
    var cachedMinReqVersion: String = "0.0"
}
