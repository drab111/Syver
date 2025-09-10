//
//  AISummaryItem.swift
//  Syver
//
//  Created by Wiktor Drab on 31/03/2025.
//

import CloudKit
import Foundation

struct AISummaryItem: Identifiable, Hashable {
    let id = UUID()
    let url: String
    let summary: String
    let label: String
    let recordID: CKRecord.ID?
}
