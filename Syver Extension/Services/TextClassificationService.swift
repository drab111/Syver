//
//  TextClassificationService.swift
//  Syver
//
//  Created by Wiktor Drab on 15/12/2025.
//

import CoreML
import NaturalLanguage
import os.log

final class TextClassificationService {
    static let shared = TextClassificationService()
    
    private init() {}
    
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
    
    // Analyzes the text language and predicts a category using CoreML
    func classify(text: String) -> String {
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
