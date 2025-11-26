//
//  SummaryDetailView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct SummaryDetailView: View {
    @ObservedObject var summaryVM: SummaryDetailViewModel
    var body: some View {
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
    }
}

#Preview {
    SummaryDetailView(summaryVM: SummaryDetailViewModel(coordinator: AppCoordinator()))
}
