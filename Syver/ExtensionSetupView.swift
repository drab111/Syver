//
//  ExtensionSetupView.swift
//  Syver
//
//  Created by Wiktor Drab on 01/04/2025.
//

import SwiftUI
import SafariServices
import os.log

struct ExtensionSetupView: View {
    
    private let contentBlockerBundleIdentifier = "com.drab.syver.ContentBlocker"
    @State private var contentBlockerEnabled: Bool = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                
                Image(systemName: "safari")
                    .font(.system(size: 64))
                    .foregroundColor(.blue)
                    .padding(.top, 40)
                
                Text("Enable Syver in Safari")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
                
                // Content Blocker
                VStack(spacing: 24) {
                    // Pierwszy box
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 10) {
                            Image(systemName: "shield.lefthalf.filled")
                                .font(.system(size: 30))
                                .foregroundColor(.blue)
                            Text("Enable Syver Content Blocker")
                                .font(.headline)
                                .foregroundColor(.white)
                        }
                        
                        Text("""
                To block ads and prevent tracking scripts, you need to enable the “Syver” Content Blocker in Safari.
                """)
                        .foregroundColor(.white.opacity(0.8))
                        
                        HStack {
                            Text("Status:")
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                            
                            Text(contentBlockerEnabled ? "Enabled" : "Disabled")
                                .foregroundColor(contentBlockerEnabled ? .green : .red)
                        }
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.black.opacity(0.2))
                    )
                    .padding(.horizontal, 20)
                    
                    // Drugi box
                    VStack(alignment: .leading, spacing: 16) {
                        HStack(spacing: 10) {
                            Image(systemName: "puzzlepiece.extension")
                                .font(.system(size: 30))
                                .foregroundColor(.blue)
                            Text("Enable Syver Web Extension")
                                .font(.headline)
                                .foregroundColor(.white)
                        }
                        
                        Text("""
                Syver also provides AI-based summarizing, auto-scrolling, and the auto cookie clicker features. To use them, make sure you enable the “Syver Extension” under Safari > Extensions.
                """)
                        .foregroundColor(.white.opacity(0.8))
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.black.opacity(0.2))
                    )
                    .padding(.horizontal, 20)
                }
                
                // Przycisk prowadzący do ustawień iOS
                Button(action: {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }) {
                    Text("Open iOS Settings")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.blue)
                        )
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
                
            }
        }
        .withGradientBackground()
        .onAppear {
            updateContentBlockerStatus()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            updateContentBlockerStatus()
        }
    }
    
    private func updateContentBlockerStatus() {
        SFContentBlockerManager.getStateOfContentBlocker(withIdentifier: contentBlockerBundleIdentifier) { state, _ in
            DispatchQueue.main.async {
                self.contentBlockerEnabled = state?.isEnabled ?? false
            }
        }
    }
}

#Preview {
    ExtensionSetupView()
}
