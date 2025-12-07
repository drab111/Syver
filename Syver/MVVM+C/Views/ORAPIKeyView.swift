//
//  ORAPIKeyView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct ORAPIKeyView: View {
    @ObservedObject var apiVM: ORAPIKeyViewModel
    @FocusState private var isFocused: Bool
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    
    var body: some View {
        ZStack {
            BackgroundView()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    header
                    instructionSection
                    inputSection
                    actionButton
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
        }
        .navigationBarHidden(true)
        .onTapGesture { isFocused = false }
        .task { apiVM.refreshData() }
    }
    
    // MARK: - Header
    private var header: some View {
        HStack {
            BackButton(isDark: isDark, action: apiVM.goBack)
            
            Text("API Key")
                .font(.largeTitle)
                .bold()
                .foregroundColor(isDark ? .white : .black)
                .padding(.leading, 8)
            
            Spacer()
        }
    }
    
    // MARK: - Instruction
    private var instructionSection: some View {
        InstructionCard(
            title: "Connect OpenRouter",
            description: "To generate AI summaries, you need an API Key from OpenRouter. Create one in your account settings and paste it below.\n\nYour key is stored locally on this device and is sent directly to OpenRouter API only. We never see or share your key.",
            isDark: isDark,
            height: 220
        )
    }
    
    // MARK: - Input Field
    private var inputSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your API Key")
                .font(.headline)
                .foregroundColor(isDark ? .white : .black)
                .padding(.leading, 4)
            
            HStack(spacing: 12) {
                // icon
                Image(systemName: "key.fill")
                    .font(.system(size: 18))
                    .foregroundColor(.gray)
                    .frame(width: 24)
                
                // input
                Group {
                    if apiVM.isSecured {
                        SecureField("sk-or-...", text: $apiVM.apiKey)
                    } else {
                        TextField("sk-or-...", text: $apiVM.apiKey)
                    }
                }
                .focused($isFocused)
                .textFieldStyle(.plain)
                .foregroundColor(isDark ? .white : .black)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .onSubmit { isFocused = false }
                
                // actions
                HStack(spacing: 16) {
                    if apiVM.apiKey.isEmpty {
                        Button(action: { UIImpactFeedbackGenerator(style: .soft).impactOccurred(); apiVM.pasteFromClipboard() }) {
                            Text("PASTE")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.gray)
                                .padding(.vertical, 4)
                                .padding(.horizontal, 8)
                                .background(isDark ? Color.white.opacity(0.03) : Color.black.opacity(0.03))
                                .cornerRadius(6)
                        }
                    } else {
                        Button(action: { UIImpactFeedbackGenerator(style: .soft).impactOccurred(); apiVM.clearKey() }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Button(action: { UIImpactFeedbackGenerator(style: .soft).impactOccurred(); apiVM.toggleSecurity() }) {
                        Image(systemName: apiVM.isSecured ? "eye.slash" : "eye")
                            .foregroundColor(.gray)
                            .opacity(0.8)
                    }
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(isDark ? Color.black.opacity(0.2) : Color.white.opacity(0.5))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(isFocused ? Color.blue.opacity(0.35) : Color.white.opacity(isDark ? 0.05 : 0.4), lineWidth: isFocused ? 2 : 1)
            )
            .animation(.easeInOut(duration: 0.2), value: isFocused)
            
            if !apiVM.isAPIKeyValid {
                Text("This doesn't look like a valid OpenRouter API key")
                    .font(.caption2)
                    .foregroundColor(.orange.opacity(0.8))
                    .padding(.leading, 4)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.25), value: apiVM.isAPIKeyValid)
    }
    
    // MARK: - Action Button
    private var actionButton: some View {
        DetailCard(title: "Get API Key", subtitle: "Open the OpenRouter keys page", system: "key.2.on.ring", isDark: isDark, destination: nil, action: apiVM.openOpenRouterKeys)
    }
    
    // MARK: - Helper
    private var glassBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(isDark ? Color.white.opacity(0.06) : Color.white.opacity(0.6))
            
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(isDark ? 0.05 : 0.4), Color.clear],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .blendMode(.overlay)
        }
    }
}

#Preview {
    ORAPIKeyView(apiVM: ORAPIKeyViewModel(coordinator: AppCoordinator(), preferencesService: PreferencesService()))
}
