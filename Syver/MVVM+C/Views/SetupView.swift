//
//  SetupView.swift
//  Syver
//
//  Created by Wiktor Drab on 21/11/2025.
//

import SwiftUI

struct SetupView: View {
    @ObservedObject var setupVM: SetupViewModel
    
    var body: some View {
        Text("SetupView")
    }
}

#Preview {
    SetupView(setupVM: SetupViewModel(coordinator: AppCoordinator()))
}
