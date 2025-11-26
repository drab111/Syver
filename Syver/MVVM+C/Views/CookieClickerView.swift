//
//  CookieClickerView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct CookieClickerView: View {
    @ObservedObject var clickerVM: CookieClickerViewModel
    var body: some View {
        Text(/*@START_MENU_TOKEN@*/"Hello, World!"/*@END_MENU_TOKEN@*/)
    }
}

#Preview {
    CookieClickerView(clickerVM: CookieClickerViewModel(coordinator: AppCoordinator()))
}
