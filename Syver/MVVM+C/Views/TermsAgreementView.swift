//
//  TermsAgreementView.swift
//  Syver
//
//  Created by Wiktor Drab on 29/11/2025.
//

import SwiftUI

struct TermsAgreementView: View {
    @ObservedObject var homeVM: HomeViewModel
    
    // persistent flag — when true, we never show this view again
    @Binding var hasAccepted: Bool
    
    // local required confirmations
    @State private var acceptedTerms: Bool = false
    @State private var acceptedPrivacy: Bool = false
    
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    
    var body: some View {
        VStack(spacing: 30) {
            header
            infoSection
            confirmationSection
            Spacer()
            actionSection
        }
    }
    
    // MARK: - Subviews
    
    private var header: some View {
        VStack(alignment: .center, spacing: 6) {
            Text("Before you start")
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(isDark ? .white : .black)
            
            Text("Please review and accept our Terms of Service and Privacy Policy")
                .font(.subheadline)
                .foregroundColor(isDark ? .gray : Color(white: 0.3))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
        }
    }
    
    private var infoSection: some View {
        VStack(spacing: 12) {
            InfoTile(title: "Terms of Service", subtitle: nil, isDark: isDark) {
                homeVM.openTermsOfService()
            }
            InfoTile(title: "Privacy Policy", subtitle: nil, isDark: isDark) {
                homeVM.openPrivacyPolicy()
            }
        }
    }
    
    private var confirmationSection: some View {
        VStack(spacing: 12) {
            ToggleRow(
                title: "Terms of Service",
                subtitle: "I have read and accept the Terms of Service",
                icon: "document.circle.fill",
                isOn: $acceptedTerms,
                sliderValue: nil,
                isDark: isDark
            )
            
            ToggleRow(
                title: "Privacy Policy",
                subtitle: "I have read and accept the Privacy Policy",
                icon: "lock.circle.fill",
                isOn: $acceptedPrivacy,
                sliderValue: nil,
                isDark: isDark
            )
        }
    }
    
    private var actionSection: some View {
        Button(action: { UIImpactFeedbackGenerator(style: .medium).impactOccurred(); hasAccepted.toggle() }) {
            Text("Accept and continue")
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(
                    (canAccept ? Color(red: 0.40, green: 0.65, blue: 0.95) : Color.gray.opacity(0.3))
                        .clipShape(Capsule())
                )
        }
        .disabled(!canAccept)
        .buttonStyle(.plain)
        .opacity(canAccept ? 1 : 0.8)
    }
    
    // MARK: - Helpers
    private var canAccept: Bool { acceptedPrivacy && acceptedTerms }
}
