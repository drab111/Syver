//
//  SafariWebExtensionHandler.swift
//  Syver Extension
//
//  Created by Wiktor Drab on 10/03/2025.
//

import SafariServices
import os.log

class SafariWebExtensionHandler: NSObject, NSExtensionRequestHandling {
    
    func beginRequest(with context: NSExtensionContext) {
        guard let request = context.inputItems.first as? NSExtensionItem else {
            context.completeRequest(returningItems: nil, completionHandler: nil)
            return
        }
        
        // Odczytujemy profil (nie zawsze potrzebne)
        let profile: UUID?
        if #available(iOS 17.0, macOS 14.0, *) {
            profile = request.userInfo?[SFExtensionProfileKey] as? UUID
        } else {
            profile = request.userInfo?["profile"] as? UUID
        }
        
        // Odczytujemy główny "message" wysłany przez background.js
        let message: Any?
        if #available(iOS 15.0, macOS 11.0, *) {
            message = request.userInfo?[SFExtensionMessageKey]
        } else {
            message = request.userInfo?["message"]
        }
        
        os_log(
            .default,
            "Received message from browser.runtime.sendNativeMessage: %@ (profile: %@)",
            String(describing: message),
            profile?.uuidString ?? "none"
        )
        
        let response = NSExtensionItem()
        
        // Sprawdzamy czy to GET_CURRENT_SETTINGS
        if let dict = message as? [String: Any],
           let action = dict["action"] as? String,
           action == "GET_CURRENT_SETTINGS"
        {
            let defaults = UserDefaults(suiteName: "group.com.drab.syver")
            let adBlock = defaults?.bool(forKey: "adBlockEnabled") ?? false
            let hideCookies = defaults?.bool(forKey: "hideCookiesEnabled") ?? false
            let autoCookies = defaults?.bool(forKey: "autoCookiesEnabled") ?? false
            
            let responseMessage: [String: Any] = [
                "adBlockEnabled": adBlock,
                "hideCookiesEnabled": hideCookies,
                "autoCookiesEnabled": autoCookies
            ]
            
            if #available(iOS 15.0, macOS 11.0, *) {
                response.userInfo = [ SFExtensionMessageKey: responseMessage ]
            } else {
                response.userInfo = [ "message": responseMessage ]
            }
            
            SFContentBlockerManager.reloadContentBlocker(withIdentifier: "com.drab.syver.ContentBlocker") { error in
                if let error = error {
                    os_log(.error, "Reload Content Blocker error: %@", error.localizedDescription)
                }
            }
            
            context.completeRequest(returningItems: [response], completionHandler: nil)
            return
        }
        
        // Sprawdzamy czy to update Ad Blocker
        if let dict = message as? [String: Any],
           let updateAdBlockDict = dict["updateAdBlock"] as? [String: Any],
           let newVal = updateAdBlockDict["adBlockEnabled"] as? Bool
        {
            // Zapisujemy w App Group
            let defaults = UserDefaults(suiteName: "group.com.drab.syver")
            defaults?.set(newVal, forKey: "adBlockEnabled")
            defaults?.synchronize()
            
            // Reload Content Blocker aby Safari pobrało nowe reguły
            SFContentBlockerManager.reloadContentBlocker(withIdentifier: "com.drab.syver.ContentBlocker") { error in
                if let error = error {
                    os_log(.error, "Reload Content Blocker error: %@", error.localizedDescription)
                }
            }
        }
        
        // Sprawdzamy czy to update hideCookies
        if let dict = message as? [String: Any],
           let updateCookiesDict = dict["updateHideCookies"] as? [String: Any],
           let newVal = updateCookiesDict["hideCookiesEnabled"] as? Bool
        {
            let defaults = UserDefaults(suiteName: "group.com.drab.syver")
            defaults?.set(newVal, forKey: "hideCookiesEnabled")
            defaults?.synchronize()
            
            // Reload content blocker
            SFContentBlockerManager.reloadContentBlocker(withIdentifier: "com.drab.syver.ContentBlocker") { error in
                if let error = error {
                    os_log(.error, "Reload Content Blocker error: %@", error.localizedDescription)
                }
            }
        }
        
        // Sprawdzamy czy to update autoCookies
        if let dict = message as? [String: Any],
           let updateCookiesDict = dict["updateAutoCookies"] as? [String: Any],
           let newVal = updateCookiesDict["autoCookiesEnabled"] as? Bool
        {
            let defaults = UserDefaults(suiteName: "group.com.drab.syver")
            defaults?.set(newVal, forKey: "autoCookiesEnabled")
            defaults?.synchronize()
        }

        
        // Sprawdzamy czy to STORE_SERVER_RESPONSE
        if let dict = message as? [String: Any],
           let storeResponseDict = dict["storeResponse"] as? [String: Any],
           let url = storeResponseDict["url"] as? String,
           let summary = storeResponseDict["summary"] as? String
        {
            let defaults = UserDefaults(suiteName: "group.com.drab.syver")
            
            // Sprawdzamy czy AI Summaries jest włączone
            let isAISummarizeEnabled = defaults?.bool(forKey: "aiSummariesEnabled") ?? false
            guard isAISummarizeEnabled else {
                // Jeśli wyłączone, to nic nie zapisujemy
                context.completeRequest(returningItems: nil, completionHandler: nil)
                return
            }
            
            var existingList = defaults?.array(forKey: "aiSummariesList") as? [[String: String]] ?? []
            let newEntry: [String: String] = [
                "url": url,
                "summary": summary
            ]
            existingList.append(newEntry)
            
            defaults?.set(existingList, forKey: "aiSummariesList")
            defaults?.synchronize()
        }
        
        // Odpowiedź
        let responseMessage = [ "echo": "OK" ]
        if #available(iOS 15.0, macOS 11.0, *) {
            response.userInfo = [ SFExtensionMessageKey: responseMessage ]
        } else {
            response.userInfo = [ "message": responseMessage ]
        }
        
        context.completeRequest(returningItems: [response], completionHandler: nil)
    }
}
