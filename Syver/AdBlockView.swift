//
//  AdBlockView.swift
//  Syver
//
//  Created by Wiktor Drab on 12/07/2025.
//

import SwiftUI
import SafariServices

struct AdBlockView: View {
    @AppStorage("adBlockEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var isAdBlockEnabled: Bool = false

    let reloadAction: () -> Void

    var body: some View {
        Form {
            Toggle("Enable Content Blocker", isOn: $isAdBlockEnabled)
                .onChange(of: isAdBlockEnabled) {
                    reloadAction()
                }

            Text("Enabling this will activate Syver’s built-in ad and tracker blocking in Safari. You may need to restart Safari for changes to take effect.")
                .font(.footnote)
                .foregroundColor(.gray)
                .padding(.top, 8)
        }
        .navigationTitle("Content Blocker")
    }
}

/*
#Preview {
    AdBlockView()
}*/
