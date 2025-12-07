//
//  SafariWebExtensionHandler.swift
//  Syver Extension
//
//  Created by Wiktor Drab on 10/03/2025.
//

import CoreML
import NaturalLanguage
import os.log
import SafariServices

class SafariWebExtensionHandler: NSObject, NSExtensionRequestHandling {
    // MARK: - Properties
    
    private let store = UserDefaults(suiteName: Constants.suiteName)
    
    // Lazy loading of ML models to save memory until needed
    private lazy var cachedModels: [String: MLModel] = {
        var models = [String: MLModel]()
        do {
            models["latin"] = try TextClassifierLatin().model
            models["cjk"] = try TextClassifierCJK().model
            models["cyrillic"] = try TextClassifierCyrillic().model
            models["arabic"] = try TextClassifierArabic().model
            models["indic"] = try TextClassifierIndic().model
        } catch { os_log(.error, "Failed to load Core ML model: %@", error.localizedDescription) }
        return models
    }()
    
    // MARK: - NSExtensionRequestHandling
    
    func beginRequest(with context: NSExtensionContext) {
        guard let item = context.inputItems.first as? NSExtensionItem, let userInfo = item.userInfo else {
            context.completeRequest(returningItems: nil)
            return
        }
        
        // Extract message from Safari (supports iOS 15+ API and legacy)
        let message: Any?
        if #available(iOS 15.0, macOS 11.0, *) {
            message = userInfo[SFExtensionMessageKey]
        } else { message = userInfo["message"] }
        
        // If message format is invalid, return empty response
        guard let messageDict = message as? [String: Any], let action = messageDict["action"] as? String else {
            context.completeRequest(returningItems: nil)
            return
        }
        
        let data = messageDict["data"] as? [String: Any]
        // Dispatch to appropriate handler
        dispatchAction(action, data: data, context: context)
    }
    
    // MARK: - Dispatching
    
    private func dispatchAction(_ action: String, data: [String: Any]?, context: NSExtensionContext) {
        switch action {
        case Constants.Actions.getSettings:
            handleGetSettings(context: context)
            
        case Constants.Actions.updateContentBlocker:
            handleUpdateContentBlocker(data: data)
            context.completeRequest(returningItems: nil)
            
        case Constants.Actions.updateCookieClicker:
            handleUpdateCookieClicker(data: data)
            context.completeRequest(returningItems: nil)
            
        case Constants.Actions.updateClickCounter:
            handleUpdateCookieCounter(data: data)
            context.completeRequest(returningItems: nil)
            
        case Constants.Actions.updateScrollSpeed:
            handleUpdateScrollSpeed(data: data)
            context.completeRequest(returningItems: nil)
            
        case Constants.Actions.updateOpenRouterAPIKey:
            handleUpdateOpenRouterAPIKey(data: data)
            context.completeRequest(returningItems: nil)
            
        case Constants.Actions.storeResponse:
            handleStoreResponse(data: data, context: context)
            
        default:
            os_log(.error, "Unknown action received: %@", action)
            context.completeRequest(returningItems: nil)
        }
    }
    
    // MARK: - Handlers
    
    private func handleGetSettings(context: NSExtensionContext) {
        let selectedModelID = store?.string(forKey: Constants.Keys.selectedModelID) ?? "—"
        let isContentBlockerOn = store?.bool(forKey: Constants.Keys.contentBlockerEnabled) ?? false
        let isCookieClickerOn = store?.bool(forKey: Constants.Keys.cookieClickerEnabled) ?? false
        let isAutoScrollOn = store?.bool(forKey: Constants.Keys.autoScrollEnabled) ?? false
        let scrollSpeed = store?.double(forKey: Constants.Keys.scrollSpeed) ?? 0.6
        let cookieCounter = store?.integer(forKey: Constants.Keys.cookieCounter) ?? 0
        let cookieAction = store?.string(forKey: Constants.Keys.cookieActions) ?? "Only Reject"
        let openRouterAPIKey = store?.string(forKey: Constants.Keys.openRouterAPIKey) ?? ""
        
        let response: [String: Any] = [
            Constants.Keys.contentBlockerEnabled: isContentBlockerOn,
            Constants.Keys.cookieClickerEnabled: isCookieClickerOn,
            Constants.Keys.Response.autoCookiesActions: cookieAction,
            Constants.Keys.cookieCounter: cookieCounter,
            Constants.Keys.Response.autoScrollHardDisabled: !isAutoScrollOn,
            Constants.Keys.scrollSpeed: scrollSpeed,
            Constants.Keys.selectedModelID: selectedModelID,
            Constants.Keys.openRouterAPIKey: openRouterAPIKey
        ]
        
        // Reload blocker to ensure sync
        SFContentBlockerManager.reloadContentBlocker(withIdentifier: Constants.contentBlockerID)
        
        sendResponse(response, to: context)
    }
    
    private func handleUpdateContentBlocker(data: [String: Any]?) {
        guard let isEnabled = data?[Constants.Keys.contentBlockerEnabled] as? Bool else { return }
        
        store?.set(isEnabled, forKey: Constants.Keys.contentBlockerEnabled)
        SFContentBlockerManager.reloadContentBlocker(withIdentifier: Constants.contentBlockerID)
    }
        
    private func handleUpdateCookieClicker(data: [String: Any]?) {
        guard let isEnabled = data?[Constants.Keys.cookieClickerEnabled] as? Bool else { return }
        store?.set(isEnabled, forKey: Constants.Keys.cookieClickerEnabled)
    }
        
    private func handleUpdateCookieCounter(data: [String: Any]?) {
        guard let count = data?[Constants.Keys.cookieCounter] as? Int else { return }
        store?.set(count, forKey: Constants.Keys.cookieCounter)
    }
        
    private func handleUpdateScrollSpeed(data: [String: Any]?) {
        guard let speed = data?[Constants.Keys.scrollSpeed] as? Double else { return }
        store?.set(speed, forKey: Constants.Keys.scrollSpeed)
    }
    
    private func handleUpdateOpenRouterAPIKey(data: [String: Any]?) {
        guard let key = data?[Constants.Keys.openRouterAPIKey] as? String else { return }
        store?.set(key, forKey: Constants.Keys.openRouterAPIKey)
    }
    
    private func handleStoreResponse(data: [String: Any]?, context: NSExtensionContext) {
        guard let url = data?["url"] as? String, let summaryText = data?["summary"] as? String else {
            context.completeRequest(returningItems: nil)
            return
        }
        
        // Perform classification
        let categoryLabel = classifyText(summaryText)
        
        // Save to CloudKit
        CloudKitManager.shared.saveSummary(url: url, summary: summaryText, label: categoryLabel) { _ in }
        
        // Acknowledge receipt
        context.completeRequest(returningItems: nil)
    }
        
    // MARK: - Helpers
        
    private func sendResponse(_ responseData: [String: Any], to context: NSExtensionContext) {
        let responseItem = NSExtensionItem()
        
        if #available(iOS 15.0, macOS 11.0, *) {
            responseItem.userInfo = [SFExtensionMessageKey: responseData]
        } else { responseItem.userInfo = ["message": responseData] }
        
        context.completeRequest(returningItems: [responseItem], completionHandler: nil)
    }
    
    /// Analyzes the text language and predicts a category using CoreML
    private func classifyText(_ text: String) -> String {
        let recognizer = NLLanguageRecognizer()
        recognizer.processString(text)
        
        guard let languageCode = recognizer.dominantLanguage?.rawValue else { return "Unknown" }
        
        var modelKey = "latin"
        
        switch languageCode {
        case "zh-Hans", "zh-Hant", "ja", "ko":
            modelKey = "cjk"
        case "ru", "uk", "bg", "kk":
            modelKey = "cyrillic"
        case "ar", "ur", "fa":
            modelKey = "arabic"
        case "hi", "mr", "bn", "ta", "te", "kn", "gu", "pa", "ml", "si":
            modelKey = "indic"
        default:
            modelKey = "latin"
        }
        
        guard let model = cachedModels[modelKey] else { return "Unknown" }
        
        do {
            let classifier = try NLModel(mlModel: model)
            return classifier.predictedLabel(for: text) ?? "Unknown"
        } catch {
            os_log(.error, "Prediction error: %@", error.localizedDescription)
            return "Unknown"
        }
    }
    
    /*
    lazy var cachedModels: [String: MLModel] = {
        var models = [String: MLModel]()
        do {
            models["latin"] = try TextClassifierLatin().model
            models["cjk"] = try TextClassifierCJK().model
            models["cyrillic"] = try TextClassifierCyrillic().model
            models["arabic"] = try TextClassifierArabic().model
            models["indic"] = try TextClassifierIndic().model
        } catch { os_log(.error, "Failed to load Core ML model: %@", error.localizedDescription) }
        return models
    }()
    
    // funkcja jest wywoływana automatycznie przez system, gdy rozszerzenie otrzymuje żądanie
    func beginRequest(with context: NSExtensionContext) {
        guard let request = context.inputItems.first as? NSExtensionItem else {
            context.completeRequest(returningItems: nil, completionHandler: nil)
            return
        }
        
        // Odczytujemy główny "message" wysłany przez background.js
        let message: Any?
        if #available(iOS 15.0, macOS 11.0, *) {
            message = request.userInfo?[SFExtensionMessageKey]
        } else {
            message = request.userInfo?["message"]
        }
        
        let response = NSExtensionItem()
        
        // Sprawdzamy czy to GET_CURRENT_SETTINGS
        if let dict = message as? [String: Any], let action = dict["action"] as? String, action == "GET_CURRENT_SETTINGS" {
            let suiteName = "group.com.drab.syver"
            let store = UserDefaults(suiteName: suiteName)
            
            let selectedModel = store?.string(forKey: "selectedModel") ?? "—"
            let contentBlockerEnabled = store?.bool(forKey: "contentBlockerEnabled") ?? false
            let cookieClickerEnabled = store?.bool(forKey: "cookieClickerEnabled") ?? false
            let autoScrollEnabled = store?.bool(forKey: "autoScrollEnabled") ?? false // nie wiem czy czegos tu nie zepsulem bo wczesniej było !(store?.bool(forKey: "autoScrollEnabled") ?? true)
            let scrollSpeed = store?.double(forKey: "scrollSpeed") ?? 0.6
            let cookieClickerCounter = store?.integer(forKey: "cookieClickerCounter") ?? -1
            let cookieClickerActionRaw = store?.string(forKey: "cookieClickerActionRaw") ?? "Only Reject"
            
            let responseMessage: [String: Any] = [
                "contentBlockerEnabled": contentBlockerEnabled,
                "cookieClickerEnabled": cookieClickerEnabled,
                "autoCookiesActions": cookieClickerActionRaw, // to trzeba później przerobić bo teraz uzywamy inaczej
                "cookieClickerCounter": cookieClickerCounter,
                "autoScrollHardDisabled": autoScrollEnabled,
                "scrollSpeed": scrollSpeed,
                "selectedModel": selectedModel
            ]
            
            // sprawdza czy system obsługuje nowsze API
            if #available(iOS 15.0, macOS 11.0, *) {
                response.userInfo = [ SFExtensionMessageKey: responseMessage ]
            } else {
                response.userInfo = [ "message": responseMessage ]
            }
            
            // wywołujemy przeładowanie blokera treści Safari o podanym identyfikatorze
            SFContentBlockerManager.reloadContentBlocker(withIdentifier: "com.drab.syver.ContentBlocker")
            
            // informujemy system, że rozszerzenie zakończyło pracę i zwracamy odpowiedź
            context.completeRequest(returningItems: [response], completionHandler: nil)
            return
        }
        
        // Sprawdzamy czy to update Content Blockera
        if let dict = message as? [String: Any], let updateAdBlockDict = dict["updateAdBlock"] as? [String: Any], let newVal = updateAdBlockDict["contentBlockerEnabled"] as? Bool {
            // Zapisujemy w App Group
            let defaults = UserDefaults(suiteName: "group.com.drab.syver")
            defaults?.set(newVal, forKey: "contentBlockerEnabled")
            defaults?.synchronize()
            
            // Reload Content Blocker aby Safari pobrało nowe reguły
            SFContentBlockerManager.reloadContentBlocker(withIdentifier: "com.drab.syver.ContentBlocker")
        }
        
        // Sprawdzamy czy to update autoCookies
        if let dict = message as? [String: Any],
           let updateCookiesDict = dict["updateAutoCookies"] as? [String: Any],
           let newVal = updateCookiesDict["cookieClickerEnabled"] as? Bool
        {
            let defaults = UserDefaults(suiteName: "group.com.drab.syver")
            defaults?.set(newVal, forKey: "cookieClickerEnabled")
            defaults?.synchronize()
        }
        
        // Sprawdzamy czy to update cookieClickerCounter
        if let dict = message as? [String: Any],
           let updateClicksDict = dict["updateAutoCookiesClicks"] as? [String: Any],
           let clickCount = updateClicksDict["clickCount"] as? Int
        {
            let defaults = UserDefaults(suiteName: "group.com.drab.syver")
            defaults?.set(clickCount, forKey: "cookieClickerCounter")
            defaults?.synchronize()
        }
        
        // Sprawdzamy czy to update scrollSpeed
        if let dict = message as? [String: Any],
           let updateScrollSpeedDict = dict["updateScrollSpeed"] as? [String: Any],
           let newSpeed = updateScrollSpeedDict["scrollSpeed"] as? Double
        {
            let defaults = UserDefaults(suiteName: "group.com.drab.syver")
            defaults?.set(newSpeed, forKey: "scrollSpeed")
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
            
            // Sprawdzenie języka tekstu
            let recognizer = NLLanguageRecognizer()
            recognizer.processString(summary)
            
            var modelKey = "latin"
            if let language = recognizer.dominantLanguage?.rawValue {
                switch language {
                case "zh-Hans", "zh-Hant", "ja", "ko":
                    modelKey = "cjk"
                case "ru", "uk", "bg", "kk":
                    modelKey = "cyrillic"
                case "ar", "ur", "fa":
                    modelKey = "arabic"
                case "hi", "mr", "bn", "ta", "te", "kn", "gu", "pa", "ml", "si":
                    modelKey = "indic"
                default:
                    modelKey = "latin"
                }
            }
            
            // Przypisanie kategorii przez model ML
            var label = "Unknown"
            if let selectedModel = cachedModels[modelKey] {
                do {
                    let classifier = try NLModel(mlModel: selectedModel)
                    label = classifier.predictedLabel(for: summary) ?? "Unknown"
                } catch {
                    print("Core ML prediction error: \(error)")
                }
            }
            
            // Zapis do CloudKit
            CloudKitManager.shared.saveSummary(url: url, summary: summary, label: label) { _ in }
        }
        
        // Odpowiedź gdy nierozpoznano polecenia
        let responseMessage = [ "echo": "OK" ]
        if #available(iOS 15.0, macOS 11.0, *) {
            response.userInfo = [ SFExtensionMessageKey: responseMessage ]
        } else {
            response.userInfo = [ "message": responseMessage ]
        }
        
        context.completeRequest(returningItems: [response], completionHandler: nil)
    }*/
}
