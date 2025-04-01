//
//  SignInView.swift
//  Syver
//
//  Created by Wiktor Drab on 01/04/2025.
//

import SwiftUI
import AuthenticationServices

struct SignInView: View {
    @EnvironmentObject var userSession: UserSession
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Welcome to Syver!")
                .font(.largeTitle)
                .bold()
                .foregroundColor(.white)
                .padding(.top, 50)
            
            Text("Please sign in to continue.")
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            
            SignInWithAppleButton(.signIn, onRequest: { request in
                    request.requestedScopes = [.fullName, .email]
                },
                
                // Obsługa wyniku autoryzacji
                onCompletion: { result in
                    switch result {
                    case .success(let authResults):
                        if let appleIDCredential = authResults.credential as? ASAuthorizationAppleIDCredential {
                            let userID = appleIDCredential.user
                            // Zapisujemy w modelu sesji
                            userSession.signIn(userID: userID)
                        }
                    case .failure(let error):
                        print("Authorization failed: \(error)")
                    }
                }
            )
            .signInWithAppleButtonStyle(.whiteOutline)
            .frame(height: 50)
            .padding(.horizontal, 40)
            
            Spacer()
        }
        .withGradientBackground()
    }
}

#Preview {
    SignInView()
}
