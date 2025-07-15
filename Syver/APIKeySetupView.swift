//
//  APIKeySetupView.swift
//  Syver
//
//  Created by Wiktor Drab on 15/07/2025.
//

import SwiftUI
import SafariServices

struct APIKeySetupView: View {
    
    @State private var showActivationGuideSheet = false
    
    var body: some View {
        VStack(spacing: 15) {
            Image(systemName: "key.fill")
                .font(.system(size: 58))
                .foregroundColor(.blue)
            
            Text("Generate Your API Key")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            
            Text("""
            To enable AI-based summaries, you’ll need to provide your own OpenRouter API key. This key must be entered directly in the Syver extension popup inside Safari.

            The key is stored securely in your browser’s local storage and never uploaded elsewhere. It is sent directly to OpenRouter to generate summaries and is never shared with any other service.
            
            
            """)

            .foregroundColor(.white.opacity(0.8))
            .font(.footnote)
            
            Text("To get your key:")
                .bold()
            
            // Zawartość w kartowym stylu
            VStack(alignment: .leading, spacing: 8) {
                //bulletItem(number: "1", text: "Open the Safari extension popup and select **Start Scrolling** or")
                bulletItem(number: "1", text: "Tap the button below to open OpenRouter.")
                bulletItem(number: "2", text: "Sign in and generate a new API key.")
                bulletItem(number: "3", text: "Copy the key and paste it into the Syver popup in Safari.")
            }
            .padding()
            
            Button(action: {
                if let url = URL(string: "https://openrouter.ai") {
                    let safariVC = SFSafariViewController(url: url)
                    if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let root = scene.windows.first?.rootViewController {
                        root.present(safariVC, animated: true)
                    }
                }
            }) {
                Text("Go to OpenRouter")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.blue)
                    )
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.black.opacity(0.2))
        )
        .padding(.horizontal, 20)
        .preferredColorScheme(.dark)
        .withGradientBackground()
        
        SectionCard {
            HStack {
                Spacer()
                Button(action: {
                    showActivationGuideSheet.toggle()
                }) {
                    Text("How to Add API Key in Safari")
                        .font(.title2.bold())
                        .foregroundColor(.blue)
                }
                Spacer()
            }
        }
        .padding()
        .sheet(isPresented: $showActivationGuideSheet) {
            VStack(spacing: 24) {
                Text("How to Add API Key in Safari")
                    .font(.title.bold())
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)
                    .padding(.top)
                
                VStack(alignment: .leading, spacing: 16) {
                    bulletItem(number: "1", text: "Open the **Safari extension popup** and paste your API key into the input field.")
                    bulletItem(number: "2", text: "Tap **Save** to store your key for use in webpage summarization.")
                    
                    Image("autoscrollPic")
                        .resizable()
                        .scaledToFit()
                        .cornerRadius(12)
                }
                .padding()
            }
            .padding()
            .preferredColorScheme(.dark)
            .withGradientBackground()
        }
    }
    @ViewBuilder
    func bulletItem(number: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(number)
                .font(.headline.bold())
                .frame(width: 24, alignment: .leading)
                .foregroundColor(.white)
            Text(LocalizedStringKey(text))
                .foregroundColor(.gray)
        }
    }
}

#Preview {
    APIKeySetupView()
}
