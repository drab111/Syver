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
    var id: UUID = UUID()
    
    // data
    var url: String = ""
    var text: String = ""
    var category: String = "Unknown"
    
    // timestamps
    var createdAt: Date = Date()
    var updatedAt: Date? = nil
    
    init(id: UUID = UUID(), url: String = "", text: String = "", category: String = "Unknown", createdAt: Date = Date(), updatedAt: Date? = nil) {
        self.id = id
        self.url = url
        self.text = text
        self.category = category
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
