//
//  SetupView.swift
//  Syver
//
//  Created by Wiktor Drab on 21/11/2025.
//

import SwiftUI

struct SetupView: View {
    @ObservedObject var setupVM: SetupViewModel
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    
    var body: some View {
        ZStack {
            BackgroundView()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    header
                    pathVisualization
                    benefitsSection
                    actionSection
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
        }
        .navigationBarHidden(true)
    }
    
    // MARK: - Subviews
    
    private var header: some View {
        HStack {
            BackButton(isDark: isDark, action: setupVM.goBack)
            
            Text("Activation")
                .font(.largeTitle)
                .bold()
                .foregroundColor(isDark ? .white : .black)
                .padding(.leading, 8)
            
            Spacer()
        }
    }
    
    private var actionSection: some View {
        DetailCard(title: "Open iOS Settings", subtitle: "", system: "gear", isDark: isDark, destination: URL(string: UIApplication.openSettingsURLString), action: nil)
    }
    
    private var pathVisualization: some View {
        VStack(spacing: 12) {
            Text("Follow these steps in Settings")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(isDark ? .white : .black)
            
            HStack(spacing: 8) {
                stepItem(icon: "gear", text: "Settings")
                arrowItem
                stepItem(icon: "safari", text: "Safari")
                arrowItem
                stepItem(icon: "puzzlepiece.extension", text: "Extensions")
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(RoundedRectangle(cornerRadius: 12)
                .fill(isDark ? Color.black.opacity(0.2) : Color.black.opacity(0.06)))
        }
    }
        
    private func stepItem(icon: String, text: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(isDark ? .gray : Color(white: 0.3))
                .frame(width: 30, height: 30)
            Text(text)
                .font(.caption2)
                .fontWeight(.bold)
                .foregroundColor(isDark ? .white : .black)
        }
        .frame(maxWidth: .infinity)
    }
        
    private var arrowItem: some View {
        Image(systemName: "chevron.right")
            .font(.caption)
            .foregroundColor(isDark ? .gray : Color(white: 0.3))
    }
        
    // MARK: - Benefits Section
        
    private var benefitsSection: some View {
        VStack(spacing: 12) {
            Text("Then enable the features you want")
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(isDark ? .white : .black)
            
            VStack(spacing: 16) {
                SetupInstructionCard(
                    title: "Syver",
                    description: "Enables the content blocker which removes many ads and trackers while you browse.",
                    isDark: isDark
                )
                
                SetupInstructionCard(
                    title: "Syver Extension",
                    description: "Enables Auto-Scroll, the Cookie Clicker, and AI-powered summaries.",
                    isDark: isDark
                )
            }
        }
        .padding(.top, 10)
    }
}

// MARK: - Helper Components

struct SetupInstructionCard: View {
    let title: String
    let description: String
    let isDark: Bool
    
    var body: some View {
        VStack(alignment: .center, spacing: 10) {
            Text(title)
                .font(.headline)
                .fontWeight(.semibold)
                .foregroundColor(isDark ? .white : .black)
                .multilineTextAlignment(.center)
            
            Text(description)
                .font(.subheadline)
                .foregroundColor(isDark ? Color(white: 0.7) : Color(white: 0.35))
                .multilineTextAlignment(.center)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .frame(height: 120)
        .frame(maxWidth: .infinity)
        .background(backgroundStyle)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
    
    private var backgroundStyle: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [(isDark ? Color.white.opacity(0.035) : Color.white.opacity(0.2)), Color.clear]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .blendMode(.overlay)
            
            // faint color accent strip (diagonal)
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(gradient: Gradient(stops: [
                        .init(color: accentColor.opacity(0.12), location: 0.0),
                        .init(color: accentColor.opacity(0.04), location: 0.3),
                        .init(color: Color.clear, location: 0.85)
                    ]), startPoint: .topTrailing, endPoint: .bottomLeading)
                )
                .mask(RoundedRectangle(cornerRadius: 18))
                .allowsHitTesting(false)
            
            // subtle glossy highlight
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(colors: [Color.white.opacity(isDark ? 0.02 : 0.06), Color.clear], startPoint: .top, endPoint: .center)
                )
                .blendMode(.overlay)
                .allowsHitTesting(false)
        }
    }
    
    private var accentColor: Color {
        isDark ? Color(red: 0.40, green: 0.65, blue: 0.95) : Color(red: 0.08, green: 0.56, blue: 0.95)
    }
}

// Prosty ButtonStyle dla efektu wciskania
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.easeInOut(duration: 0.2), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == ScaleButtonStyle {
    static var scale: ScaleButtonStyle { ScaleButtonStyle() }
}

#Preview {
    SetupView(setupVM: SetupViewModel(coordinator: AppCoordinator()))
}
