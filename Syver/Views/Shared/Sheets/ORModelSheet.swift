//
//  ORModelSheet.swift
//  Syver
//
//  Created by Wiktor Drab on 29/11/2025.
//

import SwiftUI

struct ORModelSheet: View {
    let model: AIModel
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    
    var body: some View {
        ZStack {
            BackgroundView()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    header
                    if let context = model.contextLength { statsSection(context: context) }
                    if let details = model.details, !details.isEmpty { descriptionSection(details) }
                    if let pricing = model.pricing, !pricing.isEmpty { pricingSection(pricing) }
                }
                .padding(.top, 12)
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .presentationDetents([.height(180), .medium, .large])
        .presentationDragIndicator(.visible)
    }
    
    // MARK: - Header
    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(model.name)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(isDark ? .white : .black)
                .multilineTextAlignment(.leading)
            
            HStack(spacing: 6) {
                Image(systemName: "atom")
                    .font(.caption)
                Text(model.id)
                    .font(.caption.monospaced())
            }
            .foregroundColor(isDark ? .gray : Color(white: 0.3))
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(materialBackground)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 10)
    }
    
    // MARK: - Stats (Context Window)
    private func statsSection(context: Int) -> some View {
        HStack {
            HStack(spacing: 16) {
                Image(systemName: "square.stack.3d.up")
                    .font(.title2)
                    .frame(width: 44, height: 44)
                    .background(RoundedRectangle(cornerRadius: 12).fill(isDark ? Color.white.opacity(0.03) : Color.white.opacity(0.15)))
                    .foregroundColor(isDark ? Color(white: 0.7) : Color(white: 0.35))
                VStack(alignment: .leading, spacing: 6) {
                    Text("Context Window")
                        .bold()
                        .foregroundColor(isDark ? .white : .black)
                    Text("\(formattedNumber(context)) tokens")
                        .font(.caption)
                        .foregroundColor(isDark ? .gray : Color(white: 0.3))
                }
            }
            Spacer()
        }
        .padding(12)
        .background(glassBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: Color.black.opacity(isDark ? 0.3 : 0.05), radius: 10, x: 0, y: 5)
    }
    
    // MARK: - Description
    private func descriptionSection(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("About Model")
                .font(.title2.bold())
                .foregroundColor(isDark ? .white : .black)
            
            Text(text)
                .font(.body)
                .lineSpacing(4)
                .foregroundColor(isDark ? Color(white: 0.7) : Color(white: 0.3))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Pricing Table
    private func pricingSection(_ pricing: [String: String]) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Pricing")
                .font(.title2.bold())
                .foregroundColor(isDark ? .white : .black)
            
            VStack(spacing: 0) {
                // Sort the keys so that 'prompt' comes first, then 'completion'
                let sortedKeys = pricing.keys.sorted { k1, k2 in
                    if k1.contains("prompt") { return true }
                    if k2.contains("prompt") { return false }
                    return k1 < k2
                }
                
                ForEach(Array(sortedKeys.enumerated()), id: \.element) { index, key in
                    let value = pricing[key] ?? ""
                    let isLast = index == sortedKeys.count - 1
                    
                    PricingRow(title: key, value: value, isLast: isLast, isDark: isDark)
                }
            }
            .background(glassBackground)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: Color.black.opacity(isDark ? 0.3 : 0.05), radius: 10, x: 0, y: 5)
        }
    }
    
    // MARK: - Helpers & Styles
    
    private func formattedNumber(_ number: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        if number >= 1000 {
            let doubleNum = Double(number) / 1000.0
            if doubleNum.truncatingRemainder(dividingBy: 1) == 0 {
                return "\(Int(doubleNum))k"
            }
        }
        return formatter.string(from: NSNumber(value: number)) ?? "\(number)"
    }
    
    private var materialBackground: some View {
        Capsule()
            .fill(isDark ? .ultraThinMaterial : .ultraThickMaterial)
    }
    
    private var glassBackground: some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(isDark ? Color.white.opacity(0.06) : Color.black.opacity(0.06))
    }
}

#if DEBUG
#Preview {
    ORModelSheet(model: AIModel(
        id: "model-123",
        slug: "example/model",
        name: "Example Model",
        details: "A capable general-purpose model.",
        contextLength: 128000,
        pricing: ["prompt": "$0.20 / 1M tokens", "completion": "$0.60 / 1M tokens"]
    ))
}
#endif
