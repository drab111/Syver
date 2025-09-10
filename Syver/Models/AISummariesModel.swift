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
    
    func loadFromiCloud(completion: @escaping (Error?) -> Void = { _ in }) {
        CloudKitManager.shared.fetchSummaries { [weak self] result in
            switch result {
            case .success(let records):
                let items = records.map { record -> AISummaryItem in
                    let url = record["url"] as? String ?? "No URL"
                    let summary = record["summary"] as? String ?? "No summary"
                    let label = record["label"] as? String ?? "No label"
                    
                    return AISummaryItem(
                        url: url,
                        summary: summary,
                        label: label,
                        recordID: record.recordID
                    )
                }
                self?.aiSummaries = items
                completion(nil)
                
            case .failure(let error):
                print("iCloud download error: \(error.localizedDescription)")
                completion(error)
            }
        }
    }
    
    func remove(item: AISummaryItem, completion: @escaping (Error?) -> Void) {
        // Jeśli z jakiegoś powodu recordID jest nil to nie usuwamy z iCloud
        guard let recordID = item.recordID else {
            let err = NSError(domain: "AISummariesModel", code: 0, userInfo: [NSLocalizedDescriptionKey: "RecordID is nil."])
            completion(err)
            return
        }
        
        CloudKitManager.shared.deleteSummary(recordID: recordID) { [weak self] result in
            switch result {
            case .success(let deletedID):
                // Skoro usunęliśmy z iCloud, możemy usunąć także lokalnie
                DispatchQueue.main.async {
                    self?.aiSummaries.removeAll { $0.recordID == deletedID }
                }
                completion(nil)
            case .failure(let error):
                print("Error deleting from iCloud: \(error.localizedDescription)")
                completion(error)
            }
        }
    }
    
    func update(item: AISummaryItem, newSummary: String, newLabel: String, completion: @escaping (Error?) -> Void) {
        guard let recordID = item.recordID else {
            let err = NSError(domain: "AISummariesModel", code: 0, userInfo: [NSLocalizedDescriptionKey: "RecordID is nil."])
            completion(err)
            return
        }

        CloudKitManager.shared.updateSummary(recordID: recordID, newSummary: newSummary, newLabel: newLabel) { [weak self] result in
            switch result {
            case .success(let updatedRecord):
                DispatchQueue.main.async {
                    // Po udanym zapisie, aktualizujemy również lokalny model
                    if let index = self?.aiSummaries.firstIndex(where: { $0.recordID == updatedRecord.recordID }) {
                        let url = updatedRecord["url"] as? String ?? "No URL"
                        let summary = updatedRecord["summary"] as? String ?? "No summary"
                        let label = updatedRecord["label"] as? String ?? "No label"
                        
                        // Tworzymy nowy obiekt AISummaryItem z tym samym recordID
                        let updatedItem = AISummaryItem(url: url, summary: summary, label: label, recordID: updatedRecord.recordID)
                        self?.aiSummaries[index] = updatedItem
                    }
                }
                completion(nil)
            case .failure(let error):
                print("iCloud summary update error: \(error.localizedDescription)")
                completion(error)
            }
        }
    }
}
