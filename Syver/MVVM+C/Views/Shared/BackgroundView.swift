//
//  BackgroundView.swift
//  Syver
//
//  Created by Wiktor Drab on 22/11/2025.
//

import SwiftUI

struct BackgroundView: View {
    var withLogo: Bool = true
    
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    private var vignetteColor: Color { isDark ? Color.black.opacity(0.45) : Color.black.opacity(0.08) }
    
    private var bgGradientColors: [Color] {
        if isDark {
            return [Color(white: 0.04), Color(white: 0.06), Color(white: 0.02)]
        } else { return [Color(white: 0.9), Color(white: 0.98), Color(white: 0.78)] }
    }
    
    // MARK: - Body
    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            
            ZStack {
                // Background gradient
                LinearGradient(gradient: Gradient(colors: bgGradientColors), startPoint: .top, endPoint: .bottom)
                    .ignoresSafeArea()
                
                // Subtle radial vignette to add depth
                RadialGradient(gradient: Gradient(colors: [Color.clear, vignetteColor]),
                               center: .center,
                               startRadius: 0,
                               endRadius: max(size.width, size.height) * 0.9)
                .blendMode(.multiply)
                .ignoresSafeArea()
                
                // Gentle, wide arcs — monochrome shape accents
                MonochromeShapesCanvas(isDark: isDark)
                
                // subtle texture using a faint blur circle to break perfect flatness
                Circle()
                    .fill(isDark ? Color.white.opacity(0.01) : Color.black.opacity(0.01))
                    .frame(width: min(size.width, size.height) * 0.9)
                    .blur(radius: 40)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                
                // watermark logo
                if withLogo { WatermarkLogo(isDark: isDark) }
            }
        }
    }
}

private struct MonochromeShapesCanvas: View {
    let isDark: Bool
    
    var body: some View {
        Canvas { ctx, s in
            // big soft arc
            var p = Path()
            p.move(to: CGPoint(x: -s.width * 0.2, y: s.height * 0.35))
            p.addCurve(to: CGPoint(x: s.width * 1.2, y: s.height * 0.1),
                       control1: CGPoint(x: s.width * 0.25, y: s.height * 0.05),
                       control2: CGPoint(x: s.width * 0.8, y: s.height * 0.0))
            ctx.stroke(p, with: .color(isDark ? Color.white.opacity(0.03) : Color.black.opacity(0.03)),
                       style: StrokeStyle(lineWidth: 56, lineCap: .round))
            
            // secondary thinner arc
            var p2 = Path()
            p2.move(to: CGPoint(x: -s.width * 0.1, y: s.height * 0.65))
            p2.addCurve(to: CGPoint(x: s.width * 1.1, y: s.height * 0.4),
                        control1: CGPoint(x: s.width * 0.2, y: s.height * 0.9),
                        control2: CGPoint(x: s.width * 0.7, y: s.height * 0.45))
            ctx.stroke(p2, with: .color(isDark ? Color.white.opacity(0.02) : Color.black.opacity(0.02)),
                       style: StrokeStyle(lineWidth: 28, lineCap: .round))
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private struct WatermarkLogo: View {
    let isDark: Bool
    @State private var logoOpacity: Double = 0.04
    @State private var logoOffset: CGFloat = -8
    
    var body: some View {
        Image(isDark ? "SyverLogoWhite" : "SyverLogoBlack")
            .resizable()
            .scaledToFit()
            .opacity(logoOpacity)
            .blur(radius: 0.6)
            .offset(y: -100 + logoOffset)
            .onAppear {
                withAnimation(.easeInOut(duration: 12).repeatForever(autoreverses: true)) { logoOffset = 8 }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

#Preview {
    BackgroundView(withLogo: true)
}
