//
//  Sheet.swift
//  Syver
//
//  Created by Wiktor Drab on 20/11/2025.
//

enum Sheet: Identifiable, Equatable {
    case main
    
    var id: String {
        switch self {
        case .main: return "main"
        }
    }
}
