//
//  AdBlockView.swift
//  Syver
//
//  Created by Wiktor Drab on 12/07/2025.
//
/*
import SwiftUI
import SafariServices

struct AdBlockView: View {
    @AppStorage("adBlockEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var isAdBlockEnabled: Bool = false
    
    @AppStorage("blockedContentCount", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var blockedContentCount: Int = 0

    let reloadAction: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            // Tytuł i ikona
            VStack(spacing: 12) {
                Image(systemName: "nosign")
                    .font(.system(size: 48, weight: .medium))
                    .foregroundColor(.blue)
                Text("Content Blocker")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
            }
            .padding(.top, 40)
            
            SectionCard {
                Text("Settings")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                
                Toggle(isOn: $isAdBlockEnabled) {
                    Label("Enable Content Blocker", systemImage: "play.fill")
                        .foregroundColor(.white)
                }
                .onChange(of: isAdBlockEnabled) {
                    reloadAction()
                }
            }
            
            SectionCard {
                Text("Info")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                
                Text("""
            Syver’s built-in content blocker hides ads, tracking scripts, intrusive popups, and other clutter on over 6,000 known websites.

            It works directly in Safari, blocking both network requests and visual elements (like banners or sticky bars) using advanced rules in HTML and CSS — before they even load.

            This improves page loading speed, protects your privacy, and lets you focus on real content.
            """)
                .font(.footnote)
                .foregroundColor(.gray)
            }
            
            Spacer()
        }
        .padding()
        .preferredColorScheme(.dark)
        .withGradientBackground()
    }
}
*/
