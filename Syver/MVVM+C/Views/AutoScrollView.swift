//
//  AutoScrollView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct AutoScrollView: View {
    @ObservedObject var autoscrollVM: AutoScrollViewModel
    var body: some View {
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
    }
}

#Preview {
    AutoScrollView(autoscrollVM: AutoScrollViewModel(coordinator: AppCoordinator()))
}
