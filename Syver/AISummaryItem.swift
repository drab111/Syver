//
//  AISummaryItem.swift
//  Syver
//
//  Created by Wiktor Drab on 31/03/2025.
//

import Foundation

struct AISummaryItem: Identifiable, Hashable {
    let id = UUID()
    let url: String
    let summary: String
}
