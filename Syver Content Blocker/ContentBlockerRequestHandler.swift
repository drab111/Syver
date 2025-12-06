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
        let suiteName = "group.com.drab.syver"
        let store = UserDefaults(suiteName: suiteName)
        let contentBlockerEnabled = store?.bool(forKey: "contentBlockerEnabled") ?? false
        
        // choose JSON file depending on configuration
        let resourceName: String = contentBlockerEnabled ? "blockerListAds" : "blockerListNone"
        
        let responseItem = NSExtensionItem()
        // load the specific JSON file from the bundle
        if let fileURL = Bundle.main.url(forResource: resourceName, withExtension: "json"), let attachment = NSItemProvider(contentsOf: fileURL) {
            responseItem.attachments = [attachment]
        } else { responseItem.attachments = [] }
        
        context.completeRequest(returningItems: [responseItem], completionHandler: nil)
    }
}
