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

enum CookieActionType: String, Codable, CaseIterable {
    case accept
    case reject
}

struct CookieAction: Identifiable, Codable, Equatable {
    let id: UUID
    var type: CookieActionType

    init(id: UUID = UUID(), type: CookieActionType) {
        self.id = id
        self.type = type
    }
}

class SafariWebExtensionHandler: NSObject, NSExtensionRequestHandling {
    
    lazy var cachedModels: [String: MLModel] = {
        var models = [String: MLModel]()
        do {
            models["latin"] = try TextClassifierLatin().model
            models["cjk"] = try TextClassifierCJK().model
            models["cyrillic"] = try TextClassifierCyrillic().model
            models["arabic"] = try TextClassifierArabic().model
            models["indic"] = try TextClassifierIndic().model
        } catch {
            os_log(.error, "Failed to load Core ML model: %@", error.localizedDescription)
        }
        return models
    }()
    
    // funkcja jest wywoływana automatycznie przez system, gdy rozszerzenie otrzymuje żądanie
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
            let selectedModel = defaults?.string(forKey: "aiSummarizationModel") ?? "deepseek/deepseek-chat-v3.1:free"
            let adBlock = defaults?.bool(forKey: "adBlockEnabled") ?? false
            let autoCookies = defaults?.bool(forKey: "autoCookiesEnabled") ?? false
            let autoScroll = !(defaults?.bool(forKey: "autoScrollEnabled") ?? true)
            let scrollSpeed = defaults?.double(forKey: "scrollSpeed") ?? 0.6
            let autoCookiesClickCount = defaults?.integer(forKey: "autoCookiesClickCount") ?? -1
            let autoCookiesActionsData = defaults?.data(forKey: "autoCookiesActions") ?? Data()
            var actions: [String] = []
            if let decoded = try? JSONDecoder().decode([CookieAction].self, from: autoCookiesActionsData) {
                actions = decoded.map { $0.type.rawValue } // ["reject", "accept"]
            }
            
            let responseMessage: [String: Any] = [
                "adBlockEnabled": adBlock,
                "autoCookiesEnabled": autoCookies,
                "autoCookiesActions": actions,
                "autoCookiesClickCount": autoCookiesClickCount,
                "autoScrollHardDisabled": autoScroll,
                "scrollSpeed": scrollSpeed,
                "aiSummarizationModel": selectedModel
            ]
            
            // sprawdza czy system obsługuje nowsze API
            if #available(iOS 15.0, macOS 11.0, *) {
                response.userInfo = [ SFExtensionMessageKey: responseMessage ]
            } else {
                response.userInfo = [ "message": responseMessage ]
            }
            
            // wywołujemy przeładowanie blokera treści Safari o podanym identyfikatorze
            SFContentBlockerManager.reloadContentBlocker(withIdentifier: "com.drab.syver.ContentBlocker") { error in
                if let error = error {
                    os_log(.error, "Reload Content Blocker error: %@", error.localizedDescription)
                }
            }
            
            // informujemy system, że rozszerzenie zakończyło pracę i zwracamy odpowiedź
            context.completeRequest(returningItems: [response], completionHandler: nil)
            return
        }
        
        // Sprawdzamy czy to update Content Blockera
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
        
        // Sprawdzamy czy to update autoCookies
        if let dict = message as? [String: Any],
           let updateCookiesDict = dict["updateAutoCookies"] as? [String: Any],
           let newVal = updateCookiesDict["autoCookiesEnabled"] as? Bool
        {
            let defaults = UserDefaults(suiteName: "group.com.drab.syver")
            defaults?.set(newVal, forKey: "autoCookiesEnabled")
            defaults?.synchronize()
        }
        
        // Sprawdzamy czy to update autoCookiesClickCount
        if let dict = message as? [String: Any],
           let updateClicksDict = dict["updateAutoCookiesClicks"] as? [String: Any],
           let clickCount = updateClicksDict["clickCount"] as? Int
        {
            let defaults = UserDefaults(suiteName: "group.com.drab.syver")
            defaults?.set(clickCount, forKey: "autoCookiesClickCount")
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
    }
}
