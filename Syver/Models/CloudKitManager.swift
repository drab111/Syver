//
//  CloudKitManager.swift
//  Syver
//
//  Created by Wiktor Drab on 02/04/2025.
//

import CloudKit
import Foundation
import os.log

class CloudKitManager {
    static let shared = CloudKitManager()
    private let container = CKContainer(identifier: "iCloud.com.drab.syver")
    
    // Baza prywatna – każdy użytkownik iCloud ma w niej własne dane
    private var privateDB: CKDatabase {
        return container.privateCloudDatabase
    }
    
    // MARK: - Pobieranie wszystkich streszczeń
    func fetchSummaries(completion: @escaping (Result<[CKRecord], Error>) -> Void) {
        let query = CKQuery(recordType: "Summary", predicate: NSPredicate(format: "uuid != %@", ""))
        query.sortDescriptors = [NSSortDescriptor(key: "url", ascending: true)]
        let operation = CKQueryOperation(query: query)
        var fetchedRecords: [CKRecord] = []
        
        // 10s timeout
        operation.configuration.timeoutIntervalForRequest = 10

        operation.recordMatchedBlock = { recordID, recordResult in
            switch recordResult {
            case .success(let record):
                fetchedRecords.append(record)
            case .failure(let error):
                print("Partial error for record \(recordID): \(error.localizedDescription)")
            }
        }

        operation.queryResultBlock = { result in
            DispatchQueue.main.async {
                switch result {
                case .success(_):
                    completion(.success(fetchedRecords))
                case .failure(let error):
                    completion(.failure(error))
                }
            }
        }

        // Dodajemy operację do bazy
        CKContainer(identifier: "iCloud.com.drab.syver")
            .privateCloudDatabase
            .add(operation)
    }

    // MARK: - Zapis nowego streszczenia
    func saveSummary(url: String, summary: String, label: String, completion: @escaping (Result<CKRecord, Error>) -> Void) {
        let record = CKRecord(recordType: "Summary")
        record["url"] = url
        record["summary"] = summary
        record["label"] = label
        record["uuid"] = UUID().uuidString
        
        privateDB.save(record) { savedRecord, error in
            DispatchQueue.main.async {
                if let error = error {
                    os_log(.error, "Failed to save to CloudKit: %@", error.localizedDescription)
                    completion(.failure(error))
                } else if let savedRecord = savedRecord {
                    os_log(.default, "Summary saved to CloudKit")
                    completion(.success(savedRecord))
                }
            }
        }
    }
    
    // MARK: - Usuwanie streszczenia
    func deleteSummary(recordID: CKRecord.ID, completion: @escaping (Result<CKRecord.ID, Error>) -> Void) {
        privateDB.delete(withRecordID: recordID) { deletedID, error in
            DispatchQueue.main.async {
                if let error = error {
                    os_log(.error, "Failed to delete from CloudKit: %@", error.localizedDescription)
                    completion(.failure(error))
                } else if let deletedID = deletedID {
                    os_log(.default, "Summary deleted from CloudKit")
                    completion(.success(deletedID))
                }
            }
        }
    }
    
    func updateSummary(recordID: CKRecord.ID, newSummary: String, newLabel: String, completion: @escaping (Result<CKRecord, Error>) -> Void) {
        // Najpierw pobieramy rekord z iClouda, żeby mieć jego aktualną wersję
        privateDB.fetch(withRecordID: recordID) { fetchedRecord, error in
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }

            guard let fetchedRecord = fetchedRecord else {
                DispatchQueue.main.async {
                    completion(.failure(NSError(domain: "CloudKitManager", code: -1, userInfo: [NSLocalizedDescriptionKey: "The record does not exist"])))
                }
                return
            }

            // Nadpisujemy pole "summary" i "label" nowymi wartościami
            fetchedRecord["summary"] = newSummary
            fetchedRecord["label"] = newLabel

            // Zapisujemy zmodyfikowany rekord z powrotem do CloudKit
            self.privateDB.save(fetchedRecord) { savedRecord, saveError in
                DispatchQueue.main.async {
                    if let saveError = saveError {
                        completion(.failure(saveError))
                    } else if let savedRecord = savedRecord {
                        completion(.success(savedRecord))
                    }
                }
            }
        }
    }
}
