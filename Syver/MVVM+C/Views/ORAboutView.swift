//
//  ORAboutView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct ORAboutView: View {
    @ObservedObject var aboutVM: ORAboutViewModel
    var body: some View {
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
    }
}

#Preview {
    ORAboutView(aboutVM: ORAboutViewModel(coordinator: AppCoordinator()))
}
