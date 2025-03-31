//
//  AISummariesModel.swift
//  Syver
//
//  Created by Wiktor Drab on 31/03/2025.
//

import SwiftUI
import SafariServices
import os.log

class AISummariesModel: ObservableObject {
    @Published var aiSummaries: [AISummaryItem] = []
    
    // Zmień na właściwe App Group ID
    private let userDefaults = UserDefaults(suiteName: "group.com.drab.syver")
    
    init() {
        reloadFromDefaults()
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(onUserDefaultsChanged),
            name: UserDefaults.didChangeNotification,
            object: userDefaults
        )
    }
    
    @objc private func onUserDefaultsChanged(_ notification: Notification) {
        // Gdy iOS wygeneruje to powiadomienie, odśwież
        reloadFromDefaults()
    }
    
    func reloadFromDefaults() {
        guard let defaults = userDefaults else { return }
        
        if let array = defaults.array(forKey: "aiSummariesList") as? [[String: String]] {
            let items = array.compactMap { dict -> AISummaryItem? in
                guard let url = dict["url"], let summary = dict["summary"] else {
                    return nil
                }
                return AISummaryItem(url: url, summary: summary)
            }
            aiSummaries = items
        } else {
            aiSummaries = []
        }
    }
    
    func remove(item: AISummaryItem) {
        guard let defaults = userDefaults else { return }
        
        aiSummaries.removeAll { $0.id == item.id }
        
        var existingList = defaults.array(forKey: "aiSummariesList") as? [[String: String]] ?? []
        existingList.removeAll { dict in
            dict["url"] == item.url && dict["summary"] == item.summary
        }
        
        defaults.setValue(existingList, forKey: "aiSummariesList")
        defaults.synchronize()
    }
}
