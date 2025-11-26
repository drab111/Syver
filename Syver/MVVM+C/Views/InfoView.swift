//
//  InfoView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct InfoView: View {
    @ObservedObject var infoVM: InfoViewModel
    
    var body: some View {
        Text("Info")
    }
}

#Preview {
    InfoView(infoVM: InfoViewModel(coordinator: AppCoordinator()))
}
