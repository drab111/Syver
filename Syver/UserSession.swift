//
//  UserSession.swift
//  Syver
//
//  Created by Wiktor Drab on 01/04/2025.
//

import SwiftUI
import AuthenticationServices

class UserSession: ObservableObject {
    // Zmienna przechowująca unikalny ID użytkownika uzyskany z Apple
    @Published var userID: String?
    
    init() {
        // Podczas inicjalizacji wczytujemy userID z UserDefaults (jeśli istnieje)
        self.userID = UserDefaults.standard.string(forKey: "appleUserID")
    }
    
    func signIn(userID: String) {
        // Zapisujemy w pamięci oraz w UserDefaults
        self.userID = userID
        UserDefaults.standard.set(userID, forKey: "appleUserID")
    }
    
    func signOut() {
        // Czyścimy ID z pamięci i z UserDefaults
        self.userID = nil
        UserDefaults.standard.removeObject(forKey: "appleUserID")
    }
}
