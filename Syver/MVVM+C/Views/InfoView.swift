//
//  InfoView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct InfoView: View {
    @ObservedObject var infoVM: InfoViewModel
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    
    var body: some View {
        ZStack {
            BackgroundView()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    header
                    generalSection
                    resourcesAndLegalSection
                    footerSection
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
        }
        .navigationBarHidden(true)
    }
    
    // MARK: - Header
    private var header: some View {
        HStack {
            BackButton(isDark: isDark, action: infoVM.goBack)
            
            Text("Information")
                .font(.largeTitle)
                .bold()
                .foregroundColor(isDark ? .white : .black)
                .padding(.leading, 8)
            
            Spacer()
        }
    }
    
    // MARK: - General & Support Section
    private var generalSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("General")
            
            VStack(spacing: 12) {
                DetailCard(
                    title: "About Syver", subtitle: "Discover how Syver enhances your browsing", system: "questionmark.circle.fill", isDark: isDark, destination: nil) {
                        infoVM.openOverview()
                    }
                
                DetailCard(
                    title: "Support", subtitle: "Contact us & Send Feedback", system: "envelope.circle.fill", isDark: isDark, destination: URL(string: "mailto:syver.apps@gmail.com"), action: nil)
            }
        }
    }
    
    // MARK: - Resources & Legal Section
    private var resourcesAndLegalSection: some View {
            VStack(alignment: .leading, spacing: 12) {
                sectionTitle("Resources & Legal")
                
                VStack(spacing: 12) {
                    // 1. Duży baner Support Hub
                    SupportHubBanner(isDark: isDark) {
                        infoVM.openSupportHub()
                    }
                    
                    // 2. Dwa kafelki obok siebie (Privacy & Terms)
                    HStack(spacing: 12) {
                        LegalTile(
                            title: "Terms of Service",
                            icon: "document.circle.fill",
                            isDark: isDark
                        ) { infoVM.openTermsOfService() }
                        
                        LegalTile(
                            title: "Privacy Policy",
                            icon: "lock.circle.fill",
                            isDark: isDark
                        ) { infoVM.openPrivacyPolicy() }
                    }
                }
            }
        }
    
    // MARK: - Footer Section
    private var footerSection: some View {
        VStack(spacing: 8) {
            
            Text("Syver v\(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "—")")
                .font(.caption)
                .bold()
                .foregroundColor(isDark ? .gray : .secondary)
            
            Text("© 2026 Wiktor Drab. All rights reserved.")
                .font(.caption2)
                .foregroundColor(isDark ? .gray.opacity(0.7) : .secondary.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .padding(.top, 30)
        .opacity(0.8)
    }
    
    // MARK: - Helpers
    
    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.headline)
            .foregroundColor(isDark ? .white : .black)
            .padding(.leading, 4)
            .opacity(0.9)
    }
}

struct SupportHubBanner: View {
    let isDark: Bool
    let action: () -> Void

    var body: some View {
        Button(action: { UIImpactFeedbackGenerator(style: .soft).impactOccurred(); action() }) {
            HStack(spacing: 16) {
                Image(isDark ? "SyverLogoWhite" : "SyverLogoBlack")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 56, height: 56)
                    .padding(6)

                // Tekst z większą przestrzenią
                VStack(alignment: .leading, spacing: 6) {
                    Text("Help Center")
                        .font(.headline)
                        .bold()
                        .foregroundColor(isDark ? .white : .black)

                    Text("FAQ, Documentation & More")
                        .font(.caption)
                        .foregroundColor(isDark ? .gray : Color(white: 0.3))
                }

                Spacer(minLength: 8)

                // Chevron — wizualnie dopasowane do DetailCard
                Image(systemName: "chevron.right")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(isDark ? .gray : Color(white: 0.3))
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 14)
            .frame(minHeight: 74) // więcej "oddechu"
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(isDark ? Color.black.opacity(0.20) : Color.black.opacity(0.06))
            )
            .overlay(
                // subtelne obramowanie — możesz usunąć jeśli nie chcesz stroke
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color.white.opacity(isDark ? 0.04 : 0.08), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(isDark ? 0.28 : 0.04), radius: 8, x: 0, y: 4)
            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous)) // większy area dotyku
        }
        .buttonStyle(.plain)
    }
}

/// Mniejszy, kwadratowy kafelek dla Privacy/Terms
struct LegalTile: View {
    let title: String
    let icon: String
    let isDark: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: { UIImpactFeedbackGenerator(style: .light).impactOccurred(); action() }) {
            VStack(alignment: .leading, spacing: 12) {
                // Ikona
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(isDark ? .white.opacity(0.9) : .black.opacity(0.8))
                    .frame(width: 40, height: 40)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.05))
                    )
                
                Spacer()
                
                // Tekst
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(isDark ? .white : .black)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .frame(height: 110) // Stała wysokość żeby były równe
            .background(backgroundStyle)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(isDark ? 0.05 : 0.2), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
    
    private var backgroundStyle: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [(isDark ? Color.white.opacity(0.03) : Color.white.opacity(0.4)), Color.clear]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .blendMode(.overlay)
            
            if isDark {
                Color.black.opacity(0.1)
            } else {
                Color.white.opacity(0.1)
            }
        }
    }
}

#Preview {
    InfoView(infoVM: InfoViewModel(coordinator: AppCoordinator()))
}
