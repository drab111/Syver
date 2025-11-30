//
//  SafariSheet.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SafariServices
import SwiftUI

// Opens the page inside the app
struct SafariSheet: UIViewControllerRepresentable {
    let url: URL
    
    func makeUIViewController(context: Context) -> SFSafariViewController {
        let vc = SFSafariViewController(url: url)
        vc.dismissButtonStyle = .close
        return vc
    }
    
    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}
