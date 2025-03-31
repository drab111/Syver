//
//  SceneDelegate.swift
//  Syver
//
//  Created by Wiktor Drab on 10/03/2025.
//

import SwiftUI
import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    
    // Nasz model do AI Summaries – żyje w obrębie całej sceny
    let summariesModel = AISummariesModel()
    
    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        // Główny widok ustawień, do którego wstrzykujemy model
        let contentView = SettingsView(summariesModel: summariesModel)
        
        guard let windowScene = (scene as? UIWindowScene) else { return }
        self.window = UIWindow(windowScene: windowScene)
        self.window?.rootViewController = UIHostingController(rootView: contentView)
        self.window?.makeKeyAndVisible()
    }
    
    /// Gdy aplikacja staje się aktywna (np. user wraca z Safari),
    /// chcemy upewnić się, że mamy aktualne dane w summariesModel.
    func sceneDidBecomeActive(_ scene: UIScene) {
        summariesModel.reloadFromDefaults()
    }
    
    // (Możesz też używać sceneWillEnterForeground, sceneDidEnterBackground, itd. w razie potrzeby.)
}

