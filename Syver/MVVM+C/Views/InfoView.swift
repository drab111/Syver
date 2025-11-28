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
                    legalSection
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
                    title: "About Syver", subtitle: "How Syver works", system: "questionmark.circle.fill", isDark: isDark, destination: nil) {
                        infoVM.openOverview()
                    }
                
                DetailCard(
                    title: "Support", subtitle: "Contact / Feedback", system: "envelope.circle.fill", isDark: isDark, destination: URL(string: "mailto:syver.apps@gmail.com"), action: nil)
            }
        }
    }
    
    // MARK: - Resources & Legal Section
    private var legalSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Legal")
            
            VStack(spacing: 12) {
                SupportHubBanner(isDark: isDark) {
                    infoVM.openSupportHub()
                }
                
                HStack(spacing: 12) {
                    InfoTile(title: "Terms of Service", subtitle: nil, isDark: isDark) {
                        infoVM.openTermsOfService()
                    }
                    InfoTile(title: "Privacy Policy", subtitle: nil, isDark: isDark) {
                        infoVM.openPrivacyPolicy()
                    }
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
                    .frame(width: 52, height: 52)
                    .padding(6)
                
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
                
                Image(systemName: "chevron.right")
                    .foregroundColor(isDark ? .gray : Color(white: 0.3))
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 14)
            .frame(minHeight: 65)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(isDark ? Color.black.opacity(0.20) : Color.black.opacity(0.06))
            )
            .shadow(color: Color.black.opacity(isDark ? 0.28 : 0.04), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    InfoView(infoVM: InfoViewModel(coordinator: AppCoordinator()))
}
