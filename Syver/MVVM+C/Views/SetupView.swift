//
//  SetupView.swift
//  Syver
//
//  Created by Wiktor Drab on 21/11/2025.
//

import SwiftUI

struct SetupView: View {
    @ObservedObject var viewModel: SetupViewModel
    
    var body: some View {
        Text("SetupView")
    }
}

#Preview {
    SetupView(viewModel: SetupViewModel(coordinator: AppCoordinator()))
}
