//
//  SceneDelegate.swift
//  Syver
//
//  Created by Wiktor Drab on 10/03/2025.
//

import SwiftUI
import UIKit
import AuthenticationServices

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?
    let summariesModel = AISummariesModel()
    let userSession = UserSession()
    
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // rootView decyduje, czy pokazać SignInView czy SettingsView
        let rootView = RootView()
            .environmentObject(userSession)
            .environmentObject(summariesModel)
        
        guard let windowScene = (scene as? UIWindowScene) else { return }
        self.window = UIWindow(windowScene: windowScene)
        self.window?.rootViewController = UIHostingController(rootView: rootView)
        self.window?.makeKeyAndVisible()
    }
    
    func sceneDidBecomeActive(_ scene: UIScene) {
        // Po aktywacji sprawdzamy, czy user wciąż jest autoryzowany
        if let userID = userSession.userID {
               ASAuthorizationAppleIDProvider().getCredentialState(forUserID: userID) { [weak self] (state, error) in
                   DispatchQueue.main.async {
                       switch state {
                       case .authorized:
                           // Użytkownik nadal zalogowany
                           break
                       case .revoked, .notFound, .transferred:
                           // Konto usunięte/wylogowane po stronie Apple -> signOut()
                           self?.userSession.signOut()
                       default:
                           break
                       }
                   }
               }
           }
        
        // Ładujemy ponownie listę streszczeń
        summariesModel.reloadFromDefaults()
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
}
