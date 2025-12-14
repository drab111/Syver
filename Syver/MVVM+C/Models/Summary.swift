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
    
    // sync metadata
    //var needsUpload: Bool = false     // lokalne zmiany czekające na push
    //var isDeletedLocally: Bool = false  // nie usuwamy od razu tylko czekamy aż cloudkit to zobaczy i dopiero pu udanej probie usuwamy też tu
    
    // timestamps
    var createdAt: Date = Date()
    var updatedAt: Date? = nil
    
    init(id: UUID = UUID(), url: String = "", text: String = "", category: String = "Unknown", /*needsUpload: Bool = false, isDeletedLocally: Bool = false,*/ createdAt: Date = Date(), updatedAt: Date? = nil) {
        self.id = id
        self.url = url
        self.text = text
        self.category = category
        //self.needsUpload = needsUpload
        //self.isDeletedLocally = isDeletedLocally
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
