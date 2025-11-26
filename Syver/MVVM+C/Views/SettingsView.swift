//
//  SettingsView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var settingsVM: SettingsViewModel
    
    var body: some View {
        Text("Settings")
    }
}

#Preview {
    SettingsView(settingsVM: SettingsViewModel(coordinator: AppCoordinator()))
}
