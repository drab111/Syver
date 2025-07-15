//
//  SafariWebExtensionHandler.swift
//  Syver Extension
//
//  Created by Wiktor Drab on 10/03/2025.
//

import CoreML
import Foundation
import NaturalLanguage
import os.log
import SafariServices
import SwiftSoup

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
                "scrollSpeed": scrollSpeed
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
        
        // Sprawdzamy czy to PARSE_AND_SUMMARIZE
        if let dict = message as? [String: Any],
           let parseDict = dict["parseAndSummarize"] as? [String: Any],
           let urlString = parseDict["url"] as? String,
           let apiKey = parseDict["apiKey"] as? String,
           let lang = parseDict["lang"] as? String {

            // Semafor z wartością 0 zablokuje wątek, dopóki ktoś go nie "sygnalizuje"
            let semaphore = DispatchSemaphore(value: 0)
            
            // odczyt modelu do streszczeń
            let defaults = UserDefaults(suiteName: "group.com.drab.syver")
            let selectedModel = defaults?.string(forKey: "aiSummarizationModel") ?? "deepseek/deepseek-chat-v3-0324:free"
            
            // 1: Walidacja URL i utworzenie obiektu URL
            guard let pageURL = URL(string: urlString),
                  let scheme = pageURL.scheme?.lowercased(),
                  ["http", "https"].contains(scheme) else {
                
                // Przygotowujemy odpowiedź z błędem i kończymy
                sendErrorResponse(summary: "InvalidURL", context: context)
                semaphore.signal() // Odblokowujemy semafor przed wyjściem
                _ = semaphore.wait(timeout: .distantFuture)
                return
            }

            // 2: Pobieranie zawartości HTML ze strony
            let htmlFetchTask = URLSession.shared.dataTask(with: pageURL) { htmlData, htmlResponse, htmlError in
                
                // Sprawdź błędy pobierania HTML
                guard let data = htmlData, htmlError == nil else {
                    os_log(.error, "HTML fetch error: %@", htmlError?.localizedDescription ?? "Unknown error")
                    self.sendErrorResponse(summary: "HTMLFetchError", context: context)
                    semaphore.signal()
                    return
                }
                
                // 3: Parsowanie HTML za pomocą SwiftSoup
                var extractedText = ""
                do {
                    let htmlString = String(data: data, encoding: .utf8) ?? ""
                    let doc = try SwiftSoup.parse(htmlString)
                    extractedText = try doc.text()
                } catch {
                    os_log(.error, "SwiftSoup parse error: %@", error.localizedDescription)
                    self.sendErrorResponse(summary: "HTMLParseError", context: context)
                    semaphore.signal()
                    return
                }
                
                // Przygotowanie do zapytania do OpenRouter
                let actualText = extractedText.isEmpty
                    ? "**[Could not fetch actual article text – try to guess the content based on the URL: '\(urlString)']**"
                    : extractedText

                let prompt = "The user language code is '\(lang)'. Summarize the following article in this language in 3–5 sentences:\n\(actualText)"

                guard let requestURL = URL(string: "https://openrouter.ai/api/v1/chat/completions") else {
                    self.sendErrorResponse(summary: "APIURLError", context: context)
                    semaphore.signal()
                    return
                }

                var request = URLRequest(url: requestURL)
                request.httpMethod = "POST"
                request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
                request.setValue("application/json", forHTTPHeaderField: "Content-Type")

                let payload: [String: Any] = [
                    "model": selectedModel,
                    "max_tokens": 2000,
                    "messages": [
                        ["role": "system", "content": "You are a helpful AI for summarizing articles in the language requested by the user"],
                        ["role": "user", "content": prompt]
                    ]
                ]

                do {
                    request.httpBody = try JSONSerialization.data(withJSONObject: payload, options: [])
                } catch {
                    os_log(.error, "JSON encode error: %@", error.localizedDescription)
                    self.sendErrorResponse(summary: "PayloadError", context: context)
                    semaphore.signal()
                    return
                }

                // 4: Wysłanie zapytania do OpenRouter
                let openRouterTask = URLSession.shared.dataTask(with: request) { openRouterData, _, openRouterError in
                    var summary: String? = nil

                    if let error = openRouterError {
                        os_log(.error, "OpenRouter request error: %@", error.localizedDescription)
                        summary = "OpenRouterRequestError: \(error.localizedDescription)"
                    } else if let data = openRouterData {
                        if let responseStr = String(data: data, encoding: .utf8) {
                            print("📥 OpenRouter raw response: \(responseStr)")

                            // Sprawdzenie błędu "No auth credentials"
                            if responseStr.contains("\"error\"") && responseStr.contains("No auth credentials found") {
                                summary = "NoAuthCredentialsFound"
                            }
                            // Próba parsowania poprawnej odpowiedzi
                            else if let json = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                                if let choices = json["choices"] as? [[String: Any]],
                                   let message = choices.first?["message"] as? [String: Any],
                                   let content = message["content"] as? String {
                                    summary = content.trimmingCharacters(in: .whitespacesAndNewlines)
                                }
                                // Parsowanie błędu z `error.message`
                                else if let errorObj = json["error"] as? [String: Any], let errorMsg = errorObj["message"] as? String {
                                    summary = "OpenRouterError: \(errorMsg)"
                                } else {
                                    os_log(.error, "OpenRouter JSON parsing failed")
                                    summary = "OpenRouterError: Unrecognized response format"
                                }
                            }
                        }
                    }

                    // 5: Wysyłamy ostateczny wynik do rozszerzenia
                    let responseItem = NSExtensionItem()
                    let responseMessage: [String: Any] = ["summary": summary ?? "OpenRouterAPIError"]
                    responseItem.userInfo = [SFExtensionMessageKey: responseMessage]
                    context.completeRequest(returningItems: [responseItem], completionHandler: nil)
                    
                    // Po wykonaniu całej pracy, odblokuj wątek, który czeka
                    semaphore.signal()
                }
                openRouterTask.resume()
            }
            htmlFetchTask.resume()
            
            // To zatrzyma wykonywanie funkcji beginRequest, dopóki semaphore.signal() nie zostanie wywołane
            _ = semaphore.wait(timeout: .distantFuture)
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
        
        // Odpowiedź
        let responseMessage = [ "echo": "OK" ]
        if #available(iOS 15.0, macOS 11.0, *) {
            response.userInfo = [ SFExtensionMessageKey: responseMessage ]
        } else {
            response.userInfo = [ "message": responseMessage ]
        }
        
        context.completeRequest(returningItems: [response], completionHandler: nil)
    }
    
    // Funkcja pomocnicza do wysyłania błędów
    private func sendErrorResponse(summary: String, context: NSExtensionContext) {
        let responseItem = NSExtensionItem()
        responseItem.userInfo = [SFExtensionMessageKey: ["summary": summary]]
        print("✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅✅")
        context.completeRequest(returningItems: [responseItem], completionHandler: nil)
    }
}
