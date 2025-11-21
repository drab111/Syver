//
//  SceneDelegate.swift
//  Syver
//
//  Created by Wiktor Drab on 10/03/2025.
//

import SwiftUI
import UIKit
import AuthenticationServices
/*

@main
struct SyverApp: App {
    @StateObject private var userSession = UserSession()
    @StateObject private var summariesModel = AISummariesModel()
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(userSession)
                .environmentObject(summariesModel)
                .onAppear {
                    summariesModel.loadFromiCloud()
                }
        }
    }
}


struct RootView: View {
    @EnvironmentObject var userSession: UserSession
    @EnvironmentObject var summariesModel: AISummariesModel
    
    var body: some View {
        Group {
            if let _ = userSession.userID {
                SettingsView(summariesModel: summariesModel)
            } else {
                SignInView()
            }
        }
    }
}*/
