//
//  SettingsView.swift
//  Syver
//
//  Created by Wiktor Drab on 11/03/2025.
//

import SwiftUI
import SafariServices
import os.log
import CloudKit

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
    
    @State private var showSignOutConfirmation = false
    @State private var iCloudAvailable: Bool = false
    @State private var isLoadingSummaries = false
    @State private var showSummariesView = false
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
                        .foregroundColor(.white)
                        .padding(.top, 10)
                    
                    // Syver Icon
                    Image("LargeIcon")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 120, height: 120)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .shadow(radius: 10)
                    
                    // Przycisk do nowego widoku z instrukcją
                    NavigationLink(destination: ExtensionSetupView()) {
                        Text("How to Enable Syver in Safari")
                            .font(.headline)
                            .foregroundColor(.blue)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.white.opacity(0.1))
                            )
                    }
                    
                    Divider().padding(.horizontal, 40)
                    
                    // Privacy & Security
                    groupBoxWithBackground(title: "Privacy & Security", symbol: "lock.shield") {
                        VStack(alignment: .leading, spacing: 8) {
                            Toggle("Ad Blocker", isOn: $isAdBlockEnabled)
                                .onChange(of: isAdBlockEnabled) { _ in
                                    reloadContentBlocker()
                                }
                                .foregroundColor(.white)
                            
                            Toggle("Auto Cookie Clicker", isOn: $isAutoCookiesEnabled)
                                .foregroundColor(.white)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.05))
                        )
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Toggle("Hide Cookie Banners", isOn: $isHideCookiesEnabled)
                                .onChange(of: isHideCookiesEnabled) { _ in
                                    reloadContentBlocker()
                                }
                                .foregroundColor(.white)
                            if isHideCookiesEnabled {
                                Text("⚠ Enabling this option may break functionality on some websites by hiding important cookie-related elements.")
                                    .font(.footnote)
                                    .foregroundColor(.orange)
                                    .padding(.top, 4)
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.05))
                        )
                    }
                    
                    // AI Summaries
                    groupBoxWithBackground(title: "AI Summaries", symbol: "text.magnifyingglass") {
                        VStack(alignment: .leading, spacing: 8) {
                            // Jeśli iCloud jest niedostępny, toggle jest nieaktywny i pokazujemy komunikat
                            Toggle("Enable AI Summaries", isOn: $isAISummarizeEnabled)
                                .foregroundColor(.white)
                                .disabled(!iCloudAvailable)
                            
                            if !iCloudAvailable {
                                Text("To use AI Summaries in this app, you must be logged in to iCloud and have iCloud Drive enabled.")
                                    .font(.footnote)
                                    .foregroundColor(.red)
                                    .padding(.top, 6)
                            }
                            
                            // Jeśli AI Summaries są włączone, pokazujemy przycisk do Summaries
                            if isAISummarizeEnabled {
                                if isLoadingSummaries {
                                    // Gdy trwa ładowanie z iClouda – spinner
                                    ProgressView("Syncing with iCloud…")
                                        .frame(maxWidth: .infinity, alignment: .center)
                                        .padding(.top, 8)
                                } else {
                                    // Gdy nie ładujemy danych
                                    Button {
                                        isLoadingSummaries = true
                                        summariesModel.loadFromiCloud { error in
                                            DispatchQueue.main.async {
                                                // Ignorujemy callback gdy mineło 10s
                                                guard isLoadingSummaries else { return }
                                                isLoadingSummaries = false
                                                if error == nil {
                                                    showSummariesView = true
                                                }
                                            }
                                        }
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 15) {
                                            if isLoadingSummaries {
                                                isLoadingSummaries = false
                                            }
                                        }
                                    } label: {
                                        Text("Open Summaries")
                                            .frame(maxWidth: .infinity)
                                    }
                                    .tint(.blue)
                                    .padding(.top, 8)
                                }
                                
                                NavigationLink("", destination: SummariesView(summariesModel: summariesModel), isActive: $showSummariesView)
                                    .hidden()
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.gray.opacity(0.05))
                        )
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
            .onAppear {
                checkiCloudAvailability()
            }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                checkiCloudAvailability()
            }
        }
    }
    
    // MARK: - HELPER METHODS
    
    private func checkiCloudAvailability() {
        CKContainer(identifier: "iCloud.com.drab.syver").accountStatus { status, error in
            DispatchQueue.main.async {
                if let error = error {
                    os_log(.error, "iCloud check error: %@", error.localizedDescription)
                    self.iCloudAvailable = false
                    return
                }
                
                switch status {
                case .available:
                    self.iCloudAvailable = true
                default:
                    self.iCloudAvailable = false
                    self.isAISummarizeEnabled = false
                }
            }
        }
    }
    
    private func groupBoxWithBackground<Content: View>(title: String, symbol: String? = nil, @ViewBuilder content: @escaping () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                if let symbol = symbol {
                    Image(systemName: symbol)
                        .foregroundColor(.blue)
                }
                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
            }
            content()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.black.opacity(0.2))
        )
        .padding(.horizontal, 20)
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
        .environmentObject(UserSession())
}
