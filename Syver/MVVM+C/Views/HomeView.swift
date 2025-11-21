//
//  HomeView.swift
//  Syver
//
//  Created by Wiktor Drab on 21/11/2025.
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: HomeViewModel
    var body: some View {
        Text("HomeView")
    }
}

#Preview {
    HomeView(viewModel: HomeViewModel(coordinator: AppCoordinator()))
}
