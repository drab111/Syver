//
//  CookieAction.swift
//  Syver
//
//  Created by Wiktor Drab on 01/12/2025.
//

enum CookieAction: String, Codable, CaseIterable {
    case priorityAccept = "Accept, then Reject"
    case priorityReject = "Reject, then Accept"
    case onlyAccept = "Only Accept"
    case onlyReject = "Only Reject"
    
    // titles used in the Picker UI
    var title: String {
        switch self {
        case .priorityAccept: return "Accept Priority"
        case .priorityReject: return "Reject Priority"
        case .onlyAccept: return "Accept Only"
        case .onlyReject: return "Reject Only"
        }
    }
    
    // descriptions used in the UI
    var description: String {
        switch self {
        case .priorityAccept: return "Try to ACCEPT all cookies first. If not found, try to REJECT"
        case .priorityReject: return "Try to REJECT all cookies first. If not found, try to ACCEPT"
        case .onlyAccept: return "Only attempt to ACCEPT cookies"
        case .onlyReject: return "Only attempt to REJECT cookies"
        }
    }
}
