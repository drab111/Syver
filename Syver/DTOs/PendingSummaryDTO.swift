//
//  PendingSummaryDTO.swift
//  Syver
//
//  Created by Wiktor Drab on 16/12/2025.
//

import CloudKit

struct PendingSummaryDTO {
    let cloudRecordID: CKRecord.ID
    let id: UUID
    let url: String
    let text: String
    let category: String
    let createdAt: Date
}
