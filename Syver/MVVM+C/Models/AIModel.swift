//
//  AIModel.swift
//  Syver
//
//  Created by Wiktor Drab on 21/11/2025.
//

import Foundation
import SwiftData

@Model
class AIModel {
    var id: String = UUID().uuidString
    var slug: String? = nil
    var name: String = ""
    var details: String? = nil       // description
    var contextLength: Int? = nil
    var pricingJSON: String? = nil     // pricing serialized as JSON string

    init(id: String = UUID().uuidString, slug: String? = nil, name: String = "", details: String? = nil, contextLength: Int? = nil, pricing: [String: String]? = nil) {
        self.id = id
        self.slug = slug
        self.name = name
        self.details = details
        self.contextLength = contextLength
        if let pricing = pricing, let data = try? JSONEncoder().encode(pricing), let json = String(data: data, encoding: .utf8) {
            self.pricingJSON = json
        }
    }

    var pricing: [String: String]? {
        guard let pricingJSON, let data = pricingJSON.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode([String: String].self, from: data)
    }
}

extension AIModel {
    static func fromDTO(_ dto: AIModelDTO) -> AIModel {
        AIModel(
            id: dto.id,
            slug: dto.slug,
            name: dto.name,
            details: dto.description,
            contextLength: dto.context_length,
            pricing: dto.pricing
        )
    }
}
