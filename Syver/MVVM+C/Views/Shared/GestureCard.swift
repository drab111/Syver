//
//  GestureCard.swift
//  Syver
//
//  Created by Wiktor Drab on 06/12/2025.
//

import SwiftUI

struct GestureCard: View {
    let isDark: Bool
    
    @State private var dragOffset: CGSize = .zero
    @State private var success: Bool = false
    @State private var dragStartTime: Date? = nil
    @State private var resetTask: Task<Void, Never>? = nil
    
    // thresholds match JS detection
    private let minDistance: CGFloat = 80
    private let maxVerticalDeviation: CGFloat = 60
    private let maxDuration: TimeInterval = 0.5 // seconds
    
    var body: some View {
        ZStack {
            HStack {
                Text(success ? "Gesture detected ✓" : "Swipe →")
                    .font(.headline)
                    .foregroundColor(success ? Color(red: 0.40, green: 0.65, blue: 0.95) : isDark ? .gray : Color(white: 0.3))
                    .padding()
                Spacer()
            }
            .offset(x: dragOffset.width)
        }
        .gesture(
            DragGesture(minimumDistance: 2, coordinateSpace: .local)
                .onChanged { value in
                    dragOffset = value.translation
                    // record start time on first movement
                    if dragStartTime == nil { dragStartTime = Date() }
                }
                .onEnded { value in
                    let dx = value.translation.width
                    let dy = value.translation.height
                    
                    // duration check
                    let duration: TimeInterval
                    if let start = dragStartTime {
                        duration = Date().timeIntervalSince(start)
                    } else { duration = .infinity }
                    
                    // simple checks
                    let isRightSwipe = dx >= minDistance
                    let isHorizontallyDominant = abs(dy) < maxVerticalDeviation
                    let isFastEnough = duration <= maxDuration
                    
                    if isRightSwipe && isHorizontallyDominant && isFastEnough {
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                        success = true
                        resetTask?.cancel()
                        
                        resetTask = Task { @MainActor in
                            do {
                                try await Task.sleep(nanoseconds: 2_000_000_000)
                                success = false
                            } catch {}
                        }
                    }
                    
                    // reset
                    dragOffset = .zero
                    dragStartTime = nil
                }
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Autoscroll gesture demo")
        .accessibilityHint("Perform a quick horizontal swipe to try activating Auto-Scroll")
    }
}
