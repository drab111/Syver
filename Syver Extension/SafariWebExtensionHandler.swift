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
            
        case Constants.Actions.updateAutoScroll:
            handleUpdateAutoScroll(data: data)
            context.completeRequest(returningItems: nil)
            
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
            Constants.Keys.cookieActions: cookieAction,
            Constants.Keys.cookieCounter: cookieCounter,
            Constants.Keys.autoScrollEnabled: isAutoScrollOn,
            Constants.Keys.scrollSpeed: scrollSpeed,
            Constants.Keys.selectedModelID: selectedModelID,
            Constants.Keys.openRouterAPIKey: openRouterAPIKey
        ]
        
        // Reload blocker to ensure sync
        SFContentBlockerManager.reloadContentBlocker(withIdentifier: Constants.contentBlockerID)
        
        sendResponse(response, to: context)
    }
    
    private func handleUpdateAutoScroll(data: [String: Any]?) {
        guard let isEnabled = data?[Constants.Keys.autoScrollEnabled] as? Bool else { return }
        store?.set(isEnabled, forKey: Constants.Keys.autoScrollEnabled)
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
        
        // Save to CloudKit and return response
        CloudKitManager.shared.saveSummary(url: url, summary: summaryText, label: categoryLabel) { result in
            // Prepare response for JS
            var response: [String: Any] = [:]
            switch result {
            case .success(_):
                response["received"] = true
            case .failure(let err):
                response["received"] = false
                response["error"] = err.localizedDescription
            }
            
            // Return response to background.js
            let responseItem = NSExtensionItem()
            if #available(iOS 15.0, macOS 11.0, *) {
                responseItem.userInfo = [SFExtensionMessageKey: response]
            } else { responseItem.userInfo = ["message": response] }
            
            context.completeRequest(returningItems: [responseItem], completionHandler: nil)
        }
    }
        
    // MARK: - Helpers
        
    private func sendResponse(_ responseData: [String: Any], to context: NSExtensionContext) {
        let responseItem = NSExtensionItem()
        
        if #available(iOS 15.0, macOS 11.0, *) {
            responseItem.userInfo = [SFExtensionMessageKey: responseData]
        } else { responseItem.userInfo = ["message": responseData] }
        
        context.completeRequest(returningItems: [responseItem], completionHandler: nil)
    }
    
    // Analyzes the text language and predicts a category using CoreML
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
}
