//
//  SettingsView.swift
//  Syver
//
//  Created by Wiktor Drab on 11/03/2025.
//

import SwiftUI
import SafariServices
import os.log

import SwiftUI
import SafariServices
import os.log

struct SettingsView: View {
    // MARK: - PROPERTIES
    
    private let suiteName = "group.com.drab.syver"
    private let contentBlockerBundleIdentifier = "com.drab.syver.ContentBlocker"
    
    // Flags stored in App Group
    @AppStorage("autoCookiesEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var isAutoCookiesEnabled: Bool = false
    
    @AppStorage("adBlockEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var isAdBlockEnabled: Bool = false
    
    @AppStorage("hideCookiesEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var isHideCookiesEnabled: Bool = false
    
    @AppStorage("aiSummariesEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var isAISummarizeEnabled: Bool = false
    
    // Content blocker enabled state
    @State private var contentBlockerEnabled: Bool = false
    
    // Summaries model injected from SceneDelegate
    @ObservedObject var summariesModel: AISummariesModel
    
    // MARK: - BODY
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .center, spacing: 20) {
                    
                    // Title
                    Text("Syver")
                        .font(.system(size: 24, weight: .bold))
                        .padding(.top, 10)
                        .foregroundColor(.white)
                    
                    // Professional instructions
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
                        
                        Toggle("Hide Cookie Banners", isOn: $isHideCookiesEnabled)
                            .onChange(of: isHideCookiesEnabled) { _ in
                                reloadContentBlocker()
                            }
                        
                        Toggle("Auto Cookie Clicker", isOn: $isAutoCookiesEnabled)
                    }
                    
                    // AI Summaries
                    groupBoxWithBackground(title: "AI Summaries") {
                        Toggle("Enable AI Summaries", isOn: $isAISummarizeEnabled)
                        
                        if isAISummarizeEnabled {
                            NavigationLink(destination: SummariesView(summariesModel: summariesModel)) {
                                Text("Open Summaries")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.gray)
                            .padding(.top, 8)
                        }
                    }
                    
                    // Open iOS Settings
                    Button("Open iOS Settings") {
                        // We can't jump directly to Safari > Extensions
                        // This opens your app's settings page
                        if let url = URL(string: UIApplication.openSettingsURLString) {
                            UIApplication.shared.open(url)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.gray)
                    .padding(.top, 10)
                    
                }
                .padding(20)
            }
            .withGradientBackground()   // nasz modyfikator z gradientem
            .navigationBarHidden(true)
            .onAppear {
                checkContentBlockerState()
            }
        }
    }
    
    // MARK: - HELPER METHODS
    
    private func groupBoxWithBackground<Content: View>(title: String,
                                                       @ViewBuilder content: @escaping () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
            content()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white.opacity(0.4))
        )
        .padding(.horizontal, 20)
    }
    
    private func checkContentBlockerState() {
        SFContentBlockerManager.getStateOfContentBlocker(
            withIdentifier: contentBlockerBundleIdentifier
        ) { state, error in
            DispatchQueue.main.async {
                if let state = state {
                    self.contentBlockerEnabled = state.isEnabled
                }
            }
        }
    }
    
    private func reloadContentBlocker() {
        SFContentBlockerManager.reloadContentBlocker(
            withIdentifier: contentBlockerBundleIdentifier
        ) { error in
            if let error = error {
                os_log("Error reloading content blocker: %@", error.localizedDescription)
            }
        }
    }
}

/*#Preview {
    SettingsView()
}*/
