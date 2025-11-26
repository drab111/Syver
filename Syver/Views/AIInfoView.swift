//
//  AIInfoView.swift
//  Syver
//
//  Created by Wiktor Drab on 15/07/2025.
//
/*
import SwiftUI

struct AIInfoView: View {
    @AppStorage("aiSummariesEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var isAISummarizeEnabled: Bool = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 10) {
                // Nagłówek i ikona
                VStack(spacing: 12) {
                    Image(systemName: "text.magnifyingglass")
                        .font(.system(size: 48, weight: .medium))
                        .foregroundColor(.blue)
                    Text("AI Summaries")
                        .font(.largeTitle.bold())
                        .foregroundColor(.white)
                }
                .padding(.top, 40)
                
                // Sekcja ustawień
                SectionCard {
                    Text("Settings")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                    
                    Toggle(isOn: $isAISummarizeEnabled) {
                        Label("Enable Saving Summaries", systemImage: "play.fill")
                            .foregroundColor(.white)
                    }
                }
                
                // Sekcja informacyjna
                SectionCard {
                    Text("Info")
                        .font(.title2.bold())
                        .foregroundColor(.white)
                    
                    Text("""
                    AI Summaries give you quick overviews of webpages in your preferred language using AI models from OpenRouter.

                    To use this feature, create your own API key and enter it in the Syver popup in Safari (see the button below for help). When a page is summarized, Syver sends the content of the page along with your key to OpenRouter, which returns a summary.

                    If **“Saving Summaries”** is on, summaries are also saved in this app — stored securely in your iCloud, linked to your Apple ID.
                    """)
                    .font(.footnote)
                    .foregroundColor(.gray)

                }
                
                SectionCard {
                    NavigationLink(destination: APIKeySetupView()) {
                        HStack {
                            Text("Generate Your API Key")
                                .foregroundColor(.blue)
                                .bold()
                                .padding(.leading, 6)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.gray)
                                .padding(.trailing, 6)
                        }
                        .padding(.vertical, 4)
                    }
                }
                
                SectionCard {
                    NavigationLink(destination: AIAdvancedSettingsView()) {
                        HStack {
                            Text("Advanced Settings")
                                .foregroundColor(.blue)
                                .bold()
                                .padding(.leading, 6)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.gray)
                                .padding(.trailing, 6)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .padding(.horizontal, 10)
            .preferredColorScheme(.dark)
            .withGradientBackground()
        }
    }
}

#Preview {
    AIInfoView()
}
*/
