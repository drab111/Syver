//
//  SettingsView.swift
//  Syver
//
//  Created by Wiktor Drab on 11/03/2025.
//

import SwiftUI

enum DarkModeSetting: String, CaseIterable {
    case light = "Light"
    case dark = "Dark"
    case system = "System"
}

enum CookiesSetting: String, CaseIterable {
    case accept = "Accept"
    case reject = "Reject"
    case none = "Do Nothing"
}

struct SettingsView: View {
    @State private var darkMode: DarkModeSetting = {
        let raw = UserDefaults(suiteName: "group.com.drab.Syver")?.string(forKey: "darkMode") ?? DarkModeSetting.system.rawValue
        return DarkModeSetting(rawValue: raw) ?? .system
    }() {
        didSet {
            // zapis do UserDefaults przy każdej zmianie
            UserDefaults(suiteName: "group.com.drab.Syver")?.set(darkMode.rawValue, forKey: "darkMode")
        }
    }
    @State private var cookies: CookiesSetting = {
        let raw = UserDefaults(suiteName: "group.com.drab.Syver")?.string(forKey: "cookiesMode") ?? CookiesSetting.none.rawValue
        return CookiesSetting(rawValue: raw) ?? .none
    }() {
        didSet {
            UserDefaults(suiteName: "group.com.drab.Syver")?.set(cookies.rawValue, forKey: "cookiesMode")
        }
    }
    @State private var isAdBlockEnabled: Bool = {
        UserDefaults(suiteName: "group.com.drab.Syver")?.bool(forKey: "adBlockEnabled") ?? false
    }() {
        didSet {
            UserDefaults(suiteName: "group.com.drab.Syver")?.set(isAdBlockEnabled, forKey: "adBlockEnabled")
        }
    }

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Appearance")) {
                    // Picker dla Dark Mode
                    Picker("Dark Mode", selection: $darkMode) {
                        ForEach(DarkModeSetting.allCases, id: \.self) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }

                Section(header: Text("Cookies")) {
                    Picker("Cookies Setting", selection: $cookies) {
                        ForEach(CookiesSetting.allCases, id: \.self) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }

                Section(header: Text("Ad Blocker")) {
                    Toggle("Enable AdBlock", isOn: $isAdBlockEnabled)
                }
            }
            .navigationTitle("Settings")
        }
    }
}

#Preview {
    SettingsView()
}
