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
    
    @AppStorage("autoScrollEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var isAutoScrollEnabled: Bool = false
    
    @AppStorage("autoCookiesEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var isAutoCookiesEnabled: Bool = false
    
    @AppStorage("adBlockEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var isAdBlockEnabled: Bool = false
    
    @AppStorage("aiSummariesEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var isAISummarizeEnabled: Bool = false
    
    @State private var showSignOutConfirmation = false
    @State private var iCloudAvailable: Bool = false
    @State private var isLoadingSummaries = false
    @State private var showSummariesView = false
    @State private var showSupportSheet = false
    @ObservedObject var summariesModel: AISummariesModel
    @EnvironmentObject var userSession: UserSession
    
    // MARK: - BODY
    var body: some View {
        NavigationStack {
            ScrollView {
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
                        .padding(.trailing, 15)
                        .padding(.bottom, 1)
                    }
                    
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
                    
                    // Przycisk do widoku z instrukcją włączenia rozszerzenia
                    NavigationLink(destination: SafariSetupView()) {
                        Text("Enable Syver in Safari")
                            .font(.headline)
                            .foregroundColor(.blue)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.white.opacity(0.1))
                            )
                    }
                    
                    Divider()
                        .background(Color.white.opacity(0.3))
                        .padding(.horizontal, 40)
                    
                    // Feature Settings
                    groupBoxWithBackground(title: "Feature Settings", symbol: "slider.horizontal.3") {
                        VStack(alignment: .leading, spacing: 8) {
                            NavigationLink(destination: AutoScrollView()) {
                                HStack {
                                    Image(systemName: "arrow.down.to.line")
                                        .foregroundColor(.blue)
                                        .padding(.leading, 6)
                                    Text("Auto Scroll")
                                        .foregroundColor(isAutoScrollEnabled ? .green : .red)
                                        .bold()
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                        .padding(.trailing, 6)
                                }
                                .padding(.vertical, 8)
                            }
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.gray.opacity(0.05))
                            )
                            
                            NavigationLink(destination: AdBlockView(reloadAction: reloadContentBlocker)) {
                                HStack {
                                    Image(systemName: "nosign")
                                        .foregroundColor(.blue)
                                        .padding(.leading, 6)
                                    Text("Content Blocker")
                                        .foregroundColor(isAdBlockEnabled ? .green : .red)
                                        .bold()
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                        .padding(.trailing, 6)
                                }
                                .padding(.vertical, 8)
                            }
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.gray.opacity(0.05))
                            )
                            
                            NavigationLink(destination: AutoCookiesView()) {
                                HStack {
                                    Image(systemName: "cursorarrow.click.badge.clock")
                                        .foregroundColor(.blue)
                                        .padding(.leading, 6)
                                    Text("Cookie Clicker")
                                        .foregroundColor(isAutoCookiesEnabled ? .green : .red)
                                        .bold()
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                        .padding(.trailing, 6)
                                }
                                .padding(.vertical, 8)
                            }
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.gray.opacity(0.05))
                            )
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
                            /*Toggle("Enable Saving Summaries", isOn: $isAISummarizeEnabled)
                                .foregroundColor(isAISummarizeEnabled ? .green : .red)
                                .disabled(!iCloudAvailable)*/
                            NavigationLink(destination: AIInfoView()) {
                                HStack {
                                    Text("Settings")
                                        .foregroundColor(.blue)
                                        .bold()
                                        .padding(.leading, 6)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .foregroundColor(.gray)
                                        .padding(.trailing, 6)
                                }
                                .padding(.vertical, 8)
                            }
                            .disabled(!iCloudAvailable)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.gray.opacity(0.05))
                            )
                            
                            if !iCloudAvailable {
                                Text("⚠ To enable saving summaries, you must be logged in to iCloud and have iCloud Drive enabled.")
                                    .font(.footnote)
                                    .foregroundColor(.orange)
                                    .padding(.top, 3)
                                    .padding(.bottom, 6)
                            }
                            
                            // Jeśli AI Summaries są włączone, pokazujemy przycisk do Summaries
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
                                            // Ignorujemy callback gdy mineło 15s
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
                                .font(.headline)
                                .foregroundColor(.blue)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color.white.opacity(0.1))
                                )
                            }
                            
                            NavigationLink("", destination: SummariesView(summariesModel: summariesModel), isActive: $showSummariesView)
                                .hidden()
                        }
                        .padding(.horizontal)
                        .padding(.top, 20)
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
            .preferredColorScheme(.dark)
            .withGradientBackground()
            .navigationBarHidden(true)
            .alert(isPresented: $showSignOutConfirmation) {
                Alert(
                    title: Text("Sign Out"),
                    message: Text("Are you sure you want to sign out? This will also disable saving AI summaries."),
                    primaryButton: .destructive(Text("Sign Out")) {
                        isAISummarizeEnabled = false
                        userSession.signOut()
                    },
                    secondaryButton: .cancel()
                )
            }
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
        .frame(maxWidth: .infinity)
        .padding(.horizontal)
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
