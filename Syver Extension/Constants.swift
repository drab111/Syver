//
//  Constants.swift
//  Syver
//
//  Created by Wiktor Drab on 04/12/2025.
//

struct Constants {
    static let suiteName = "group.com.drab.syver"
    static let contentBlockerID = "com.drab.syver.ContentBlocker"
    
    struct Actions {
        static let getSettings = "GET_SETTINGS"
        static let updateContentBlocker = "UPDATE_CONTENT_BLOCKER"
        static let updateCookieClicker = "UPDATE_COOKIE_CLICKER"
        static let updateClickCounter = "UPDATE_CLICK_COUNTER"
        static let updateScrollSpeed = "UPDATE_SCROLL_SPEED"
        static let updateOpenRouterAPIKey = "UPDATE_OPENROUTER_API_KEY"
        static let storeResponse = "STORE_RESPONSE"
    }
    
    struct Keys {
        static let selectedModelID = "selectedModelID"
        static let contentBlockerEnabled = "contentBlockerEnabled"
        static let cookieClickerEnabled = "cookieClickerEnabled"
        static let autoScrollEnabled = "autoScrollEnabled"
        static let scrollSpeed = "scrollSpeed"
        static let cookieCounter = "cookieClickerCounter"
        static let cookieActions = "cookieClickerActionRaw"
        static let openRouterAPIKey = "openRouterAPIKey"
        
        struct Response {
            static let autoCookiesActions = "autoCookiesActions"
            static let autoScrollHardDisabled = "autoScrollHardDisabled"
        }
    }
}
