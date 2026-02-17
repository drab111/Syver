//
//  ThemeService.swift
//  Syver
//
//  Created by Wiktor Drab on 23/11/2025.
//

import SwiftUI

protocol ThemeServiceProtocol: AnyObject {
    var storedScheme: String { get set }
}

class ThemeService: ObservableObject, ThemeServiceProtocol {
    @AppStorage("colorScheme", store: UserDefaults(suiteName: "group.com.drab.syver"))
    var storedScheme: String = "system"
    
    var selectedScheme: ColorScheme? {
        switch storedScheme {
        case "light": return .light
        case "dark": return .dark
        default: return nil
        }
    }
}
