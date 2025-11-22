//
//  AIModelCache.swift
//  Syver
//
//  Created by Wiktor Drab on 21/11/2025.
//

import Foundation
import SwiftData

@Model
class AIModelCache {
    var lastFetchedAt: Date? = nil
    var ttlHours: Int = 24

    init(lastFetchedAt: Date? = nil, ttlHours: Int = 24) {
        self.lastFetchedAt = lastFetchedAt
        self.ttlHours = ttlHours
    }

    var isExpired: Bool {
        guard let lastFetchedAt else { return true }
        return Date().timeIntervalSince(lastFetchedAt) > Double(ttlHours * 3600)
    }
}
