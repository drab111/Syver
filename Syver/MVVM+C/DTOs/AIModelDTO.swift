//
//  AIModelDTO.swift
//  Syver
//
//  Created by Wiktor Drab on 21/11/2025.
//

import Foundation

struct AIModelDTO: Decodable {
    let id: String
    let slug: String?
    let name: String
    let description: String?
    let context_length: Int?
    let pricing: [String: String]?
}
