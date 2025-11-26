//
//  OverviewView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct OverviewView: View {
    @ObservedObject var overviewVM: OverviewViewModel
    var body: some View {
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
    }
}

#Preview {
    OverviewView(overviewVM: OverviewViewModel(coordinator: AppCoordinator()))
}
