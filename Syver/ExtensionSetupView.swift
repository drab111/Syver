//
//  ExtensionSetupView.swift
//  Syver
//
//  Created by Wiktor Drab on 01/04/2025.
//

import SwiftUI
import SafariServices

struct ExtensionSetupView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("Get Started with Syver")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
                    .padding(.top, 40)
                
                Text("Choose how you want to begin:")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.8))
                
                Spacer()
                
                VStack(spacing: 24) {
                    card(
                        title: "Enable Syver in Safari",
                        subtitle: "Setup Syver content blocker and extension.",
                        systemImage: "safari",
                        imageSize: 40,
                        destination: SafariSetupView()
                    )
                    
                    card(
                        title: "Your Syver Toolkit",
                        subtitle: "Get familiar with the functions and their benefits.",
                        systemImage: "wrench.and.screwdriver",
                        imageSize: 30,
                        destination: ToolkitView()
                    )
                    
                    card(
                        title: "Add Your OpenRouter API Key",
                        subtitle: "Enable AI-powered webpage summaries.",
                        systemImage: "key.fill",
                        imageSize: 34,
                        destination: APIKeySetupView()
                    )
                }
                .padding(.horizontal, 20)
                
                Spacer()
            }
            .padding()
            .withGradientBackground()
        }
    }
    
    @ViewBuilder
    private func card<T: View>(title: String, subtitle: String, systemImage: String, imageSize: CGFloat, destination: T) -> some View {
        NavigationLink(destination: destination) {
            HStack(spacing: 18) {
                Image(systemName: systemImage)
                    .font(.system(size: imageSize))
                    .foregroundColor(.white)
                    .frame(width: 60, height: 60)
                    .background(Color.blue)
                    .clipShape(Circle())
                
                VStack(alignment: .center, spacing: 6) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                }
                .frame(maxWidth: .infinity)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.white.opacity(0.6))
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(Color.black.opacity(0.3))
                    .shadow(color: Color.black.opacity(0.3), radius: 10, x: 0, y: 5)
            )
        }
    }
}

struct SafariSetupView: View {
    
    private let contentBlockerBundleIdentifier = "com.drab.syver.ContentBlocker"
    @State private var contentBlockerEnabled: Bool = false
    
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "safari")
                .font(.system(size: 64))
                .foregroundColor(.blue)
                .padding(.top, 40)
            
            Text("Enable Syver in Safari")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
            
            // Content Blocker
            VStack(spacing: 24) {
                // Pierwszy box
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 10) {
                        Image(systemName: "shield.lefthalf.filled")
                            .font(.system(size: 30))
                            .foregroundColor(.blue)
                        Text("Enable Syver Content Blocker")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                    
                    Text("""
            To block ads and prevent tracking scripts, you need to enable the “Syver” Content Blocker in Safari.
            """)
                    .foregroundColor(.white.opacity(0.8))
                    
                    HStack {
                        Text("Status:")
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                        
                        Text(contentBlockerEnabled ? "Enabled" : "Disabled")
                            .foregroundColor(contentBlockerEnabled ? .green : .red)
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.black.opacity(0.2))
                )
                .padding(.horizontal, 20)
                
                // Drugi box
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 10) {
                        Image(systemName: "puzzlepiece.extension")
                            .font(.system(size: 30))
                            .foregroundColor(.blue)
                        Text("Enable Syver Web Extension")
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                    
                    Text("""
            Syver also provides AI-based summarizing, auto-scrolling, and the auto cookie clicker features. To use them, make sure you enable the “Syver Extension” under Safari > Extensions.
            """)
                    .foregroundColor(.white.opacity(0.8))
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.black.opacity(0.2))
                )
                .padding(.horizontal, 20)
            }
            
            // Przycisk prowadzący do ustawień iOS
            Button(action: {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }) {
                Text("Open iOS Settings")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.blue)
                    )
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
        .onAppear {
            updateContentBlockerStatus()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            updateContentBlockerStatus()
        }
        .withGradientBackground()
    }
        
    
    private func updateContentBlockerStatus() {
        SFContentBlockerManager.getStateOfContentBlocker(withIdentifier: contentBlockerBundleIdentifier) { state, _ in
            DispatchQueue.main.async {
                self.contentBlockerEnabled = state?.isEnabled ?? false
            }
        }
    }
}

struct ToolkitView: View {
    
    struct Feature: Identifiable {
        var id = UUID()
        var icon: String
        var title: String
        var description: String
    }
    
    private let features: [Feature] = [
        Feature(icon: "arrow.down.to.line", title: "Auto Scroll", description: "Autoscroll lets you read articles hands-free by automatically scrolling down the page for you. You can tap anywhere on the screen to pause it at any time, and adjust the scrolling speed using a simple slider. This feature needs to be enabled manually from the extension popup whenever you visit a new page."),
        Feature(icon: "nosign", title: "Ad Blocker", description: "This feature blocks ads and tracking scripts across more than 6,000 websites. It works as a Safari content blocker, which means it operates entirely on-device and doesn’t see your browsing data. Due to Safari’s limitations, it can't block every ad or tracker, especially dynamic or inline ones — but it still helps speed up browsing and reduce distractions."),
        Feature(icon: "cursorarrow.click.badge.clock", title: "Auto Cookie Clicker", description: "This feature attempts to automatically dismiss cookie banners when visiting websites. It uses a script that looks for common labels and layouts to identify cookie-related popups. The script first tries to reject cookies if possible. If no 'Reject' option is found, it will then attempt to accept them instead. Due to the wide variety of banner styles across websites, this feature may not always work as expected — it's more of a helpful shortcut than a guaranteed solution."),
        Feature(icon: "text.magnifyingglass", title: "AI Summaries", description: "AI Summaries provide a quick overview of a webpage’s content using generative AI. When triggered, the extension sends the current page’s URL to a secure backend server, which then attempts to fetch the content and summarize it. If the page isn’t publicly accessible, the AI might not be able to retrieve it. All summaries are saved to iCloud, making them accessible across all your devices signed in with the same Apple ID. You can view, edit, and delete them at any time in the host app. To use this feature, you’ll need to add your own OpenRouter API key inside the Syver extension popup in Safari.")
    ]
    
    var body: some View {
        ScrollView {
            VStack(alignment: .center, spacing: 18) {
                Image(systemName: "wrench.and.screwdriver")
                    .font(.system(size: 54))
                    .foregroundColor(.blue)
                    .padding(.top, 40)
                
                Text("Your Syver Toolkit")
                    .font(.system(size: 24, weight: .bold))
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.top, 10)
                    .padding(.horizontal, 20)
                    .frame(maxWidth: .infinity, alignment: .center)
                
                Divider()
                    .background(Color.white.opacity(0.3))
                    .padding(.horizontal, 40)
                
                ForEach(features) { feature in
                    VStack {
                        HStack(alignment: .top, spacing: 12) {
                            Image(systemName: feature.icon)
                                .foregroundColor(.blue)
                                .font(.system(size: 24))
                                .frame(width: 28)
                            
                            VStack(alignment: .leading, spacing: 5) {
                                Text(feature.title)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                Text(feature.description)
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.8))
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.black.opacity(0.2))
                    )
                    .padding(.horizontal, 20)
                    
                    Divider()
                        .background(Color.white.opacity(0.3))
                        .padding(.horizontal, 40)
                }
            }
        }
        .withGradientBackground()
    }
}

struct APIKeySetupView: View {
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "key.fill")
                .font(.system(size: 58))
                .foregroundColor(.blue)
            
            Text("Add Your OpenRouter API Key")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            
            Text("""
        To enable AI-based summaries, you’ll need to provide your own OpenRouter API key. This key must be entered directly in the Syver extension popup inside Safari.
        
        The key is stored securely in your browser’s local storage. It is never uploaded or shared, and it is only used to generate summaries within this app.
        
        To get your key:
        1. Tap the button below to open OpenRouter.
        2. Sign in and generate a new API key.
        3. Copy the key and paste it into the Syver popup in Safari.
        """)
            .foregroundColor(.white.opacity(0.8))
            
            Button(action: {
                if let url = URL(string: "https://openrouter.ai") {
                    let safariVC = SFSafariViewController(url: url)
                    if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let root = scene.windows.first?.rootViewController {
                        root.present(safariVC, animated: true)
                    }
                }
            }) {
                Text("Go to OpenRouter")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.blue)
                    )
            }
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.black.opacity(0.2))
        )
        .padding(.horizontal, 20)
        .withGradientBackground()
    }
}

#Preview {
    ExtensionSetupView()
}
