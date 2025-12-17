//
//  CloudImportService.swift
//  Syver
//
//  Created by Wiktor Drab on 16/12/2025.
//

import CloudKit

protocol CloudImportServiceProtocol {
    func fetchPendingSummaries() async throws -> [PendingSummaryDTO]
    func deletePendingSummaries(_ items: [PendingSummaryDTO]) async
}

final class CloudImportService: CloudImportServiceProtocol {
    private let container: CKContainer
    private let database: CKDatabase
    
    init() {
        container = CKContainer(identifier: "iCloud.com.drab.syver")
        database = container.privateCloudDatabase
    }
    
    func fetchPendingSummaries() async throws -> [PendingSummaryDTO] {
        let predicate = NSPredicate(value: true) // does not impose any conditions on records
        let query = CKQuery(recordType: "PendingSummary", predicate: predicate)
        query.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: true)]
        
        // fetching records
        let (matchResults, _) = try await database.records(matching: query)
        
        var dtos: [PendingSummaryDTO] = []
        
        for (recordID, result) in matchResults {
            switch result {
            case .success(let record):
                // parse records
                if let idString = record["id"] as? String,
                   let uuid = UUID(uuidString: idString),
                   let url = record["url"] as? String,
                   let text = record["text"] as? String,
                   let category = record["category"] as? String,
                   let createdAt = record["createdAt"] as? Date {
                    
                    let dto = PendingSummaryDTO(cloudRecordID: recordID, id: uuid, url: url, text: text, category: category, createdAt: createdAt)
                    dtos.append(dto)
                }
            case .failure:
                // ignore corrupted records
                continue
            }
        }
        
        return dtos
    }
    
    func deletePendingSummaries(_ items: [PendingSummaryDTO]) async {
        guard !items.isEmpty else { return }
        
        let recordIDsToDelete = items.map { $0.cloudRecordID }
        do {
            _ = try await database.modifyRecords(saving: [], deleting: recordIDsToDelete)
        } catch { print("Error deleting records: \(error.localizedDescription)") }
    }
}
