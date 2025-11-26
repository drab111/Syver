//
//  ContentBlockerView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct ContentBlockerView: View {
    @ObservedObject var blockerVM: ContentBlockerViewModel
    var body: some View {
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
    }
}

#Preview {
    ContentBlockerView(blockerVM: ContentBlockerViewModel(coordinator: AppCoordinator()))
}
