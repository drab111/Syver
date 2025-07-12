//
//  AutoCookiesView.swift
//  Syver
//
//  Created by Wiktor Drab on 12/07/2025.
//

import SwiftUI

struct AutoCookiesView: View {
    @AppStorage("autoCookiesEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var isAutoCookiesEnabled: Bool = false

    var body: some View {
        Form {
            Toggle("Enable Auto Cookie Clicker", isOn: $isAutoCookiesEnabled)

            if isAutoCookiesEnabled {
                Text("⚠ This feature is experimental and may not work on all websites. Cookie banners vary widely in design, so automatic handling might be unreliable.")
                    .font(.footnote)
                    .foregroundColor(.yellow)
            }
        }
        .navigationTitle("Auto Cookies")
    }
}


#Preview {
    AutoCookiesView()
}
