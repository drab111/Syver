//
//  ORModelView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct ORModelView: View {
    @ObservedObject var modelVM: ORModelViewModel
    var body: some View {
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
    }
}

#Preview {
    ORModelView(modelVM: ORModelViewModel(coordinator: AppCoordinator()))
}
