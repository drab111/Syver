//
//  AISummariesModel.swift
//  Syver
//
//  Created by Wiktor Drab on 31/03/2025.
//

import CloudKit
import SafariServices
import SwiftUI

class AISummariesModel: ObservableObject {
    @Published var aiSummaries: [AISummaryItem] = []
    
    init() {
        loadFromiCloud()
    }
    
    func loadFromiCloud() {
        CloudKitManager.shared.fetchSummaries { [weak self] result in
            switch result {
            case .success(let records):
                let items = records.map { record -> AISummaryItem in
                    let url = record["url"] as? String ?? "No URL"
                    let summary = record["summary"] as? String ?? "No summary"
                    
                    return AISummaryItem(
                        url: url,
                        summary: summary,
                        recordID: record.recordID
                    )
                }
                self?.aiSummaries = items
                
            case .failure(let error):
                print("iCloud download error: \(error.localizedDescription)")
            }
        }
    }
    
    func remove(item: AISummaryItem) {
        // Jeśli z jakiegoś powodu recordID jest nil to nie usuwamy z iCloud
        guard let recordID = item.recordID else {
            return
        }
        
        CloudKitManager.shared.deleteSummary(recordID: recordID) { [weak self] result in
            switch result {
            case .success(let deletedID):
                // Skoro usunęliśmy z iCloud, możemy usunąć także lokalnie
                DispatchQueue.main.async {
                    self?.aiSummaries.removeAll { $0.recordID == deletedID }
                }
            case .failure(let error):
                print("Error deleting from iCloud: \(error.localizedDescription)")
            }
        }
    }
    
    func update(item: AISummaryItem, newSummary: String) {
        guard let recordID = item.recordID else {
            return
        }

        CloudKitManager.shared.updateSummary(recordID: recordID, newSummary: newSummary) { [weak self] result in
            switch result {
            case .success(let updatedRecord):
                DispatchQueue.main.async {
                    // Po udanym zapisie, aktualizujemy również lokalny model
                    if let index = self?.aiSummaries.firstIndex(where: { $0.recordID == updatedRecord.recordID }) {
                        let url = updatedRecord["url"] as? String ?? "No URL"
                        let summary = updatedRecord["summary"] as? String ?? "No summary"
                        
                        // Tworzymy nowy obiekt AISummaryItem z tym samym recordID
                        let updatedItem = AISummaryItem(url: url, summary: summary, recordID: updatedRecord.recordID)
                        self?.aiSummaries[index] = updatedItem
                    }
                }
            case .failure(let error):
                print("iCloud summary update error: \(error.localizedDescription)")
            }
        }
    }
}
