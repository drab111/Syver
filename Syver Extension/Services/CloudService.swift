//
//  CloudService.swift
//  Syver
//
//  Created by Wiktor Drab on 15/12/2025.
//

import CloudKit

final class CloudService {
    static let shared = CloudService()
    
    private let container: CKContainer
    private let database: CKDatabase
    
    private init() {
        container = CKContainer(identifier: "iCloud.com.drab.syver")
        database = container.privateCloudDatabase
    }
    
    func savePendingSummary(url: String, text: String, category: String) async throws {
        let record = CKRecord(recordType: "PendingSummary")
        
        record["id"] = UUID().uuidString
        record["url"] = url
        record["text"] = text
        record["category"] = category
        record["createdAt"] = Date()
        
        try await database.save(record)
    }
}
