//
//  ContentBlockerRequestHandler.swift
//  Syver Content Blocker
//
//  Created by Wiktor Drab on 31/03/2025.
//

import Foundation
import SafariServices

class ContentBlockerRequestHandler: NSObject, NSExtensionRequestHandling {
    
    func beginRequest(with context: NSExtensionContext) {
        let defaults = UserDefaults(suiteName: "group.com.drab.syver")
        
        let adBlockEnabled = defaults?.bool(forKey: "adBlockEnabled") ?? false
        let hideCookiesEnabled = defaults?.bool(forKey: "hideCookiesEnabled") ?? false
        
        let item = NSExtensionItem()
        
        // Wybór pliku JSON w zależności od konfiguracji:
        let resourceName: String
        
        switch (adBlockEnabled, hideCookiesEnabled) {
        case (false, false):
            // Ani reklamy, ani cookies
            resourceName = "blockerListNone"
            
        case (true, false):
            // Tylko reklamy
            resourceName = "blockerListAds"
            
        case (false, true):
            // Tylko cookies
            resourceName = "blockerListCookies"
            
        case (true, true):
            // I reklamy, i cookies
            resourceName = "blockerListAdsAndCookies"
        }
        
        // Ładujemy konkretny plik JSON z bundla
        if let fileURL = Bundle.main.url(forResource: resourceName, withExtension: "json") {
            let attachment = NSItemProvider(contentsOf: fileURL)!
            item.attachments = [attachment]
        } else {
            item.attachments = []
        }
        
        context.completeRequest(returningItems: [item], completionHandler: nil)
    }
}
