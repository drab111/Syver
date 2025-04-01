//
//  SettingsView.swift
//  Syver
//
//  Created by Wiktor Drab on 11/03/2025.
//

import SwiftUI
import SafariServices
import os.log

struct SettingsView: View {
    
    // MARK: - PROPERTIES
    private let suiteName = "group.com.drab.syver"
    private let contentBlockerBundleIdentifier = "com.drab.syver.ContentBlocker"
    
    @AppStorage("autoCookiesEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var isAutoCookiesEnabled: Bool = false
    
    @AppStorage("adBlockEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var isAdBlockEnabled: Bool = false
    
    @AppStorage("hideCookiesEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var isHideCookiesEnabled: Bool = false
    
    @AppStorage("aiSummariesEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var isAISummarizeEnabled: Bool = false
    
    @State private var contentBlockerEnabled: Bool = false
    @State private var showSignOutConfirmation = false
    @ObservedObject var summariesModel: AISummariesModel
    @EnvironmentObject var userSession: UserSession
    
    // MARK: - BODY
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .center, spacing: 20) {
                    // Title
                    Text("Syver")
                        .font(.system(size: 28, weight: .bold))
                        .padding(.top, 10)
                        .foregroundColor(.white)
                    
                    Text("""
To fully enjoy Syver features, you must enable two components in Safari:
1. “Syver” (Content Blocker)
2. “Syver Extension” (Web Extension)

How to do that:
• Open the iOS Settings app
• Scroll down and tap Safari
• Select “Extensions”
• Make sure both “Syver” and “Syver Extension” are turned ON
""")
                    .font(.callout)
                    .foregroundColor(Color.white.opacity(0.9))
                    .multilineTextAlignment(.leading)
                    .padding(.horizontal, 30)
                    
                    // Open iOS Settings
                    Button("Open iOS Settings") {
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }
                    .tint(.blue)
                    .padding(.top, 10)
                    
                    // Content blocker status
                    VStack(spacing: 8) {
                        Text("Syver Content Blocker Enabled:")
                            .font(.headline)
                            .foregroundColor(.white)
                        Text(contentBlockerEnabled ? "Yes" : "No")
                            .foregroundColor(contentBlockerEnabled ? .green : .red)
                    }
                    
                    Divider().padding(.horizontal, 40)
                    
                    // Privacy & Security
                    groupBoxWithBackground(title: "Privacy & Security") {
                        Toggle("Ad Blocker", isOn: $isAdBlockEnabled)
                            .onChange(of: isAdBlockEnabled) { _ in
                                reloadContentBlocker()
                            }
                            .foregroundColor(.white)
                        
                        Toggle("Hide Cookie Banners", isOn: $isHideCookiesEnabled)
                            .onChange(of: isHideCookiesEnabled) { _ in
                                reloadContentBlocker()
                            }
                            .foregroundColor(.white)
                        
                        Toggle("Auto Cookie Clicker", isOn: $isAutoCookiesEnabled)
                            .foregroundColor(.white)
                    }
                    
                    // AI Summaries
                    groupBoxWithBackground(title: "AI Summaries") {
                        Toggle("Enable AI Summaries", isOn: $isAISummarizeEnabled)
                            .foregroundColor(.white)
                        
                        if isAISummarizeEnabled {
                            NavigationLink(destination: SummariesView(summariesModel: summariesModel)) {
                                Text("Open Summaries")
                                    .frame(maxWidth: .infinity)
                            }
                            .tint(.blue)
                            .padding(.top, 8)
                        }
                    }
                    
                    // Sign Out
                    Button("Sign Out") {
                        showSignOutConfirmation = true
                    }
                    .foregroundColor(.red)
                    .padding(.bottom, 20)
                }
                .padding(20)
            }
            .withGradientBackground()
            .navigationBarHidden(true)
            .onAppear {
                updateContentBlockerStatus()
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                updateContentBlockerStatus()
            }
            .alert(isPresented: $showSignOutConfirmation) {
                Alert(
                    title: Text("Sign Out"),
                    message: Text("Are you sure you want to sign out?"),
                    primaryButton: .destructive(Text("Sign Out")) {
                        userSession.signOut()
                    },
                    secondaryButton: .cancel()
                )
            }
        }
    }
    
    // MARK: - HELPER METHODS
    private func groupBoxWithBackground<Content: View>(title: String, @ViewBuilder content: @escaping () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.white)
            content()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gray.opacity(0.1))
        )
        .padding(.horizontal, 20)
    }
    
    private func updateContentBlockerStatus() {
        SFContentBlockerManager.getStateOfContentBlocker(withIdentifier: contentBlockerBundleIdentifier) { state, _ in
            DispatchQueue.main.async {
                self.contentBlockerEnabled = state?.isEnabled ?? false
            }
        }
    }
    
    private func reloadContentBlocker() {
        SFContentBlockerManager.reloadContentBlocker(withIdentifier: contentBlockerBundleIdentifier) { error in
            if let error = error {
                os_log("Error reloading content blocker: %@", error.localizedDescription)
            }
        }
    }
}

#Preview {
    let summariesModel = AISummariesModel()
    SettingsView(summariesModel: summariesModel)
}
