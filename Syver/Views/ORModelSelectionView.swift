//
//  ORModelSelectionView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct ORModelSelectionView: View {
    @ObservedObject var modelVM: ORModelSelectionViewModel
    @State private var rotation: Double = 0
    @FocusState private var isSearchFocused: Bool
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    
    var body: some View {
        ZStack {
            BackgroundView()
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header & filters area
                VStack(spacing: 16) {
                    header
                    searchAndFilters
                    Divider()
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 10)
                
                // Scrollable content
                ScrollView(showsIndicators: false) {
                    modelsList
                        .padding(.top, 20)
                        .padding(.bottom, 40)
                        .padding(.horizontal, 16)
                }
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .navigationBarHidden(true)
        .onTapGesture { isSearchFocused = false }
        .alert("Update Failed", isPresented: $modelVM.alertError) {
            Button("OK", role: .cancel) { UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
        } message: {
            Text("We couldn't refresh the available AI models. You're seeing the last saved version. Please check your internet connection")
        }
        .task {
            modelVM.refreshData()
            await modelVM.loadModels()
        }
    }
    
    // MARK: - Header
    private var header: some View {
        HStack {
            BackButton(isDark: isDark, action: modelVM.goBack)
            
            Text("Select Model")
                .font(.largeTitle)
                .bold()
                .foregroundColor(isDark ? .white : .black)
                .padding(.leading, 8)
            
            Spacer()
            
            // Refresh button
            Button {
                Task {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    withAnimation(.easeInOut(duration: 0.8)) { rotation += 360 }
                    await modelVM.refreshModels()
                }
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.title3)
                    .bold()
                    .rotationEffect(.degrees(rotation))
                    .frame(width: 54, height: 54)
            }
            .foregroundColor(isDark ? .gray : .black)
            .disabled(modelVM.isLoading)
        }
    }
    
    // MARK: - Search & Filters
    private var searchAndFilters: some View {
        VStack(spacing: 12) {
            // Search bar
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                
                TextField("Search models...", text: $modelVM.searchText)
                    .textFieldStyle(.plain)
                    .foregroundColor(isDark ? .white : .black)
                    .focused($isSearchFocused)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .onSubmit { isSearchFocused = false }
                
                if !modelVM.searchText.isEmpty {
                    Button { modelVM.searchText = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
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
                    .stroke(Color.white.opacity(isDark ? 0.1 : 0.4), lineWidth: 1)
            )
            
            // Advanced filters row
            HStack(alignment: .top, spacing: 12) {
                // Min context logic
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Min Context")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Spacer()
                        Text(formatContext(modelVM.minContextLength))
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.gray)
                    }
                    
                    Slider(value: $modelVM.minContextLength, in: 0...400000, step: 1000)
                        .tint(.gray)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.05))
                .cornerRadius(18)
                
                // Free only toggle
                Button(action: {
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    withAnimation { modelVM.showFreeOnly.toggle() }
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: modelVM.showFreeOnly ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(.gray)
                        Text("Free Only")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.gray)
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
                    .background(isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.05))
                    .cornerRadius(18)
                }
            }
        }
    }
    
    // MARK: - Models List
    @ViewBuilder
    private var modelsList: some View {
        if modelVM.isLoading && modelVM.filteredModels.isEmpty {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: isDark ? .white : .black))
                .padding(.top, 100)
        } else if modelVM.filteredModels.isEmpty {
            emptyState
        } else {
            LazyVStack(spacing: 12) {
                ForEach(modelVM.filteredModels, id: \.id) { model in
                    modelRow(model)
                }
            }
        }
    }
    
    @ViewBuilder
    private func modelRow(_ model: AIModel) -> some View {
        let isSelected = modelVM.selectedModelName == model.name
        
        HStack(spacing: 16) {
            // Leading icon
            ZStack {
                Circle()
                    .fill(isSelected ? Color(red: 0.40, green: 0.65, blue: 0.95) : (isDark ? Color.white.opacity(0.1) : Color.black.opacity(0.05)))
                    .frame(width: 44, height: 44)
                
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundColor(.white)
                        .font(.headline)
                } else {
                    Text(String(model.name.prefix(1)))
                        .font(.headline)
                        .foregroundColor(isDark ? .white : .black)
                }
            }
            
            // Details
            VStack(alignment: .leading, spacing: 4) {
                Text(model.name)
                    .font(.headline)
                    .foregroundColor(isDark ? .white : .black)
                
                Text(model.id)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(1)
            }
            
            Spacer()
            
            // Badges
            VStack(alignment: .trailing, spacing: 6) {
                if let ctx = model.contextLength {
                    Text("\(formatContext(Double(ctx))) ctx")
                        .font(.caption2)
                        .fontWeight(.bold)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 3)
                        .background(isDark ? Color.white.opacity(0.1) : Color.black.opacity(0.05))
                        .cornerRadius(6)
                        .foregroundColor(isDark ? .gray : Color(white: 0.3))
                }
                
                if modelVM.isModelFree(model) {
                    Text("FREE")
                        .font(.caption2)
                        .fontWeight(.heavy)
                        .foregroundColor(.green)
                } else {
                    Text("PAID")
                        .font(.caption2)
                        .fontWeight(.heavy)
                        .foregroundColor(.orange)
                }
            }
            
            // Info button
            Button {
                UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                modelVM.openOpenRouterModelSheet(model: model)
            } label: {
                Image(systemName: "info.circle.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .frame(width: 36, height: 36)
                    .background(RoundedRectangle(cornerRadius: 12).fill(isDark ? Color.white.opacity(0.03) : Color.black.opacity(0.05)))
                    .foregroundColor(isDark ? Color(white: 0.7) : Color(white: 0.35))
            }
            .buttonStyle(.plain)
            .padding(.leading, 6)
            .accessibilityLabel("Model details")
        }
        .padding(16)
        .background(glassBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: Color.black.opacity(isSelected ? 0.2 : 0.05), radius: 10, x: 0, y: 5)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(isSelected ? Color.blue.opacity(0.35) : Color.white.opacity(isDark ? 0.05 : 0.4), lineWidth: isSelected ? 2 : 1)
        )
        .contentShape(RoundedRectangle(cornerRadius: 18))
        .onTapGesture { // make the whole row tappable (select model)
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            withAnimation { modelVM.selectModel(model) }
        }
    }
    
    // MARK: - Helpers
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 40))
                .foregroundColor(.gray)
            Text("No models found")
                .font(.headline)
                .foregroundColor(isDark ? .white : .black)
            Text("Try adjusting your filters")
                .font(.subheadline)
                .foregroundColor(.gray)
        }
        .padding(.top, 60)
    }
    
    private func formatContext(_ value: Double) -> String {
        if value >= 1000 {
            return String(format: "%.0fk", value / 1000)
        }
        return String(format: "%.0f", value)
    }

    private var glassBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            (isDark ? Color.white.opacity(0.035) : Color.white.opacity(0.20)),
                            Color.clear
                        ]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .blendMode(.overlay)
            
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
            
            // Subtle glossy highlight on top
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(colors: [Color.white.opacity(isDark ? 0.02 : 0.06), Color.clear],
                                   startPoint: .top,
                                   endPoint: .center)
                )
                .blendMode(.overlay)
                .allowsHitTesting(false)
        }
    }
    
    // Accent color
    private var accentColor: Color {
        isDark ? Color(red: 0.40, green: 0.65, blue: 0.95) : Color(red: 0.08, green: 0.56, blue: 0.95)
    }
}

#if DEBUG
import SwiftData
#Preview {
    let container = try! ModelContainer(
        for: AIModel.self, AIModelCache.self, Summary.self,
        configurations: .init(isStoredInMemoryOnly: true)
    )
    
    let context = ModelContext(container)
    
    let vm = ORModelSelectionViewModel(
        coordinator: PreviewCoordinator(),
        dataStoreService: DataStoreService(context: context),
        aiModelService: AIModelService(apiClient: APIClient()),
        preferencesService: PreferencesService()
    )

    return ORModelSelectionView(modelVM: vm)
}
#endif
