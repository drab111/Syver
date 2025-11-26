//
//  AutoScrollView.swift
//  Syver
//
//  Created by Wiktor Drab on 12/07/2025.
//

/*import SwiftUI

struct AutoScrollView: View {
    @AppStorage("autoScrollEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var isAutoScrollEnabled: Bool = false
    
    @AppStorage("scrollSpeed", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var scrollSpeed: Double = 0.6
    
    @State private var showActivationGuidetSheet = false
    
    var body: some View {
        VStack(spacing: 24) {
            // Tytuł i ikona
            VStack(spacing: 12) {
                Image(systemName: "arrow.down.to.line")
                    .font(.system(size: 48, weight: .medium))
                    .foregroundColor(.blue)
                Text("Auto Scroll")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
            }
            .padding(.top, 40)
            
            // Sekcja ustawień
            SectionCard {
                Text("Settings")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                
                Toggle(isOn: $isAutoScrollEnabled) {
                    Label("Enable Auto Scroll", systemImage: "play.fill")
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Scroll Speed")
                        .foregroundColor(.white)
                        .font(.headline)
                    
                    Slider(value: $scrollSpeed, in: 0.25...1.0, step: 0.001)
                    Text(String(format: "Current Speed: %.3f", scrollSpeed))
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            
            // Opis funkcji
            SectionCard {
                Text("Info")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                
                Text("Auto Scroll is useful for hands-free reading of long articles or documentation in Safari. Works best on websites with static content.")
                    .font(.footnote)
                    .foregroundColor(.gray)
                
                Text("To stop scrolling at any time, just **touch and hold** anywhere on the screen.")
                    .font(.footnote)
                    .foregroundColor(.gray)
            }
            
            // Sekcja uruchamiania
            SectionCard {
                HStack {
                    Spacer()
                    Button(action: {
                        showActivationGuidetSheet.toggle()
                    }) {
                        Text("Activation Guide")
                            .font(.title2.bold())
                            .foregroundColor(.blue)
                    }
                    Spacer()
                }
            }
            
            Spacer()
        }
        .padding()
        .preferredColorScheme(.dark)
        .withGradientBackground()
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showActivationGuidetSheet) {
            VStack(spacing: 24) {
                // Nagłówek
                Text("How to Activate Auto Scroll")
                    .font(.title.bold())
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white)
                    .padding(.top)
                
                // Zawartość w kartowym stylu
                VStack(alignment: .leading, spacing: 16) {
                    //bulletItem(number: "1", text: "Open the Safari extension popup and select **Start Scrolling** or")
                    bulletItem(number: "", text: "In Safari, **slowly swipe up a short distance** on the blue-highlighted area shown below. This will instantly activate Auto Scroll.")
                    
                    Image("autoscrollPic")
                        .resizable()
                        .scaledToFit()
                        .cornerRadius(12)
                }
                .padding()
            }
            .padding()
            .withGradientBackground()
        }
    }
    
    @ViewBuilder
    func bulletItem(number: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(number)
                .font(.headline.bold())
                .frame(width: 24, alignment: .leading)
                .foregroundColor(.white)
            Text(LocalizedStringKey(text)) // umożliwia bold w ** **
                .foregroundColor(.gray)
        }
    }
}

struct SectionCard<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12, content: content)
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.1))
            )
    }
}

#Preview {
    AutoScrollView()
}
*/
