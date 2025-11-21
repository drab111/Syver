//
//  Summary.swift
//  Syver
//
//  Created by Wiktor Drab on 21/11/2025.
//

import Foundation
import SwiftData

@Model
final class Summary {
    // Unikalny identyfikator — SwiftData + CloudKit
    @Attribute(.unique) var id: UUID
    
    var url: String
    var text: String
    var category: String
    
    var createdAt: Date
    var updatedAt: Date?
    
    init(id: UUID = UUID(), url: String, text: String, category: String, createdAt: Date = Date(), updatedAt: Date? = nil) {
        self.id = id
        self.url = url
        self.text = text
        self.category = category
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
