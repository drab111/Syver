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
    @State private var showSupportSheet = false
    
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
            
            VStack(alignment: .center, spacing: 20) {
                HStack {
                    Spacer()
                    Button(action: {
                        showSupportSheet.toggle()
                    }) {
                        Text("Support")
                            .font(.caption2)
                            .foregroundColor(.white)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 12)
                            .background(Color.blue.opacity(0.8))
                            .clipShape(Capsule())
                            .shadow(radius: 3)
                    }
                    .padding(.trailing, 20)
                    .padding(.bottom, 15)
                }
            }
        }
        .preferredColorScheme(.dark)
        .withGradientBackground()
        .sheet(isPresented: $showSupportSheet) {
            ZStack {
                Color.clear
                VStack(spacing: 20) {
                    Spacer()
                    Image("LargeIcon")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .shadow(radius: 10)
                    Text("Need Help?")
                        .foregroundColor(.white)
                        .font(.title2)
                        .bold()
                    Link("Contact us at syver.apps@gmail.com", destination: URL(string: "mailto:syver.apps@gmail.com")!)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding()
                    Spacer()
                    Spacer()
                    Button("Close") {
                        showSupportSheet = false
                    }
                    .font(.headline)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white.opacity(0.1))
                    )
                }
                .padding()
            }
            .withGradientBackground()
        }
    }
}

#Preview {
    SignInView()
}
