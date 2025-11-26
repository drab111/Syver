//
//  SummariesView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct SummariesView: View {
    @ObservedObject var summariesVM: SummariesViewModel
    var body: some View {
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
    }
}

#Preview {
    SummariesView(summariesVM: SummariesViewModel(coordinator: AppCoordinator()))
}
