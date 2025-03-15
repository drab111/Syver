//
//  SettingsView.swift
//  Syver
//
//  Created by Wiktor Drab on 11/03/2025.
//

import SwiftUI

struct SettingsView: View {
    
    @State private var isAutoCookiesEnabled: Bool = {
        UserDefaults(suiteName: "group.com.drab.Syver")?.bool(forKey: "cookiesMode") ?? false
    }() {
        didSet {
            UserDefaults(suiteName: "group.com.drab.Syver")?.set(isAutoCookiesEnabled, forKey: "cookiesMode")
        }
    }
    
    @State private var isAdBlockEnabled: Bool = {
        UserDefaults(suiteName: "group.com.drab.Syver")?.bool(forKey: "adBlockEnabled") ?? false
    }() {
        didSet {
            UserDefaults(suiteName: "group.com.drab.Syver")?.set(isAdBlockEnabled, forKey: "adBlockEnabled")
        }
    }
    
    @State private var isPopupBlockEnabled: Bool = {
        UserDefaults(suiteName: "group.com.drab.Syver")?.bool(forKey: "popupBlockerEnabled") ?? false
    }() {
        didSet {
            UserDefaults(suiteName: "group.com.drab.Syver")?.set(isPopupBlockEnabled, forKey: "popupBlockerEnabled")
        }
    }
    
    @State private var isAutoScrollEnabled: Bool = {
        UserDefaults(suiteName: "group.com.drab.Syver")?.bool(forKey: "autoScrollEnabled") ?? false
    }() {
        didSet {
            UserDefaults(suiteName: "group.com.drab.Syver")?.set(isAutoScrollEnabled, forKey: "autoScrollEnabled")
        }
    }
    
    @State private var scrollSpeed: Double = {
        return UserDefaults(suiteName: "group.com.drab.Syver")?.double(forKey: "scrollSpeed") ?? 0.5
    }() {
        didSet {
            UserDefaults(suiteName: "group.com.drab.Syver")?.set(scrollSpeed, forKey: "scrollSpeed")
        }
    }
    
    @State private var isAISummarizeEnabled: Bool = {
        UserDefaults(suiteName: "group.com.drab.Syver")?.bool(forKey: "aiSummariesEnabled") ?? false
    }() {
        didSet {
            UserDefaults(suiteName: "group.com.drab.Syver")?.set(isAISummarizeEnabled, forKey: "aiSummariesEnabled")
        }
    }
    
    // Mock Sign in with Apple
    @State private var isSignedIn: Bool = false

    var body: some View {
        NavigationView {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 8) {
                        if isSignedIn {
                            HStack {
                                Image(systemName: "person.crop.circle.fill")
                                    .font(.largeTitle)
                                    .foregroundColor(.blue)
                                
                                VStack(alignment: .leading) {
                                    Text("Signed in as:")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                    Text("John Appleseed")
                                        .font(.headline)
                                }
                            }
                            .padding(.vertical, 4)
                            
                            Button(action: {
                                isSignedIn = false
                            }) {
                                Text("Sign Out")
                                    .foregroundColor(.red)
                            }
                            
                        } else {
                            Button(action: {
                                isSignedIn = true
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: "applelogo")
                                        .font(.title3)
                                    Text("Sign in with Apple")
                                        .font(.headline)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(Color.black)
                                .foregroundColor(.white)
                                .cornerRadius(8)
                            }
                        }
                    }
                } header: {
                    Text("User Account")
                } footer: {
                    if isSignedIn {
                        Text("Your settings will be synced to your account.")
                    }
                }
                
                // MARK: - Privacy & Security
                Section {
                    Toggle(isOn: $isAutoCookiesEnabled) {
                        Label("Automatic Cookies", systemImage: "checkmark.circle")
                    }
                    
                    Toggle(isOn: $isAdBlockEnabled) {
                        Label("Enable AdBlock", systemImage: "shield.lefthalf.filled")
                    }
                    
                    Toggle(isOn: $isPopupBlockEnabled) {
                        Label("Block Pop-ups", systemImage: "exclamationmark.bubble")
                    }
                } header: {
                    Text("Privacy & Security")
                }
                
                // MARK: - Auto Scroll
                Section {
                    Toggle(isOn: $isAutoScrollEnabled) {
                        Label("Enable Auto Scroll", systemImage: "arrow.down.to.line")
                    }
                    
                    if isAutoScrollEnabled {
                        HStack {
                            Text("Speed")
                            Slider(value: $scrollSpeed, in: 0.1...1.0, step: 0.1)
                        }
                    }
                } header: {
                    Text("Auto Scroll")
                } footer: {
                    if isAutoScrollEnabled {
                        Text("Set how fast the page should scroll automatically.")
                    }
                }
                
                // MARK: - AI Summaries
                Section {
                    Toggle(isOn: $isAISummarizeEnabled) {
                        Label("Enable AI Summaries", systemImage: "brain.head.profile")
                    }
                    
                    if isAISummarizeEnabled {
                        NavigationLink(destination: SummariesManagementView()) {
                            Text("Manage Summaries")
                        }
                    }
                } header: {
                    Text("AI Summaries")
                } footer: {
                    if isAISummarizeEnabled {
                        Text("Your summaries will be saved to your account.")
                    }
                }
            }
            .listStyle(InsetGroupedListStyle())
            .navigationBarTitle("Settings", displayMode: .inline)
        }
    }
}

// MARK: - Placeholder dla widoku zarządzania notatkami (AI Summaries)
struct SummariesManagementView: View {
    var body: some View {
        VStack(spacing: 16) {
            Text("AI Summaries")
                .font(.title)
                .bold()
            
            Text("AI Summaries.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .navigationTitle("Manage Summaries")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    SettingsView()
}
