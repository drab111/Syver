//
//  Sheet.swift
//  Syver
//
//  Created by Wiktor Drab on 20/11/2025.
//

import Foundation

enum Sheet: Identifiable, Equatable {
    case safari(URL), ormodel(AIModel), update
    
    var id: String {
        switch self {
        case .safari(let url):
            return url.absoluteString
        case .ormodel(let model):
            return model.id
        case .update:
            return "update"
        }
    }
}
