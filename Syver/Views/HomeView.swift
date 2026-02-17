//
//  HomeView.swift
//  Syver
//
//  Created by Wiktor Drab on 21/11/2025.
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var homeVM: HomeViewModel
    @State private var rotation: Double = 0
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    
    var body: some View {
        ZStack {
            BackgroundView()
                .ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                Group {
                    if homeVM.hasAcceptedTerms == false {
                        TermsAgreementView(homeVM: homeVM, hasAccepted: $homeVM.hasAcceptedTerms)
                    } else {
                        VStack(spacing: 20) {
                            header
                            quickInfoPanel
                            featuresSection
                            openRouterSection
                            modelsStrip
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
        }
        .alert("Update Failed", isPresented: $homeVM.alertError) {
            Button("OK", role: .cancel) { UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
        } message: {
            Text("We couldn't refresh the available AI models. You're seeing the last saved version. Please check your internet connection")
        }
        .task {
            homeVM.refreshData()
            await withTaskGroup(of: Void.self) { group in
                group.addTask { await homeVM.loadModels() }
                group.addTask { await homeVM.checkForUpdates() }
            }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active { Task { await homeVM.checkForUpdates() } }
        }
    }
    
    // MARK: - Header
    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Syver")
                    .font(.largeTitle)
                    .bold()
                    .foregroundColor(isDark ? .white : .black)
                Text("Safari Extension")
                    .font(.subheadline)
                    .foregroundColor(isDark ? .gray : Color(white: 0.35))
            }
            
            Spacer()
            
            HStack(spacing: 12) {
                // Quick actions
                ShareLink(
                    items: [URL(string: "https://apps.apple.com/app/syver/id6744258944?utm_source=share")!],
                    subject: Text("Syver"),
                    message: Text("Syver — Safari extension that makes your browsing faster, cleaner, and smarter"),
                    preview: { (_: URL) in
                        SharePreview("Syver", image: Image("LargeIcon"))
                    }
                ) { headerIcon("square.and.arrow.up") }
                
                Button {
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    homeVM.openInfo()
                } label: { headerIcon("info") }
                
                Button {
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    homeVM.openSettings()
                } label: { headerIcon("gearshape") }
            }
        }
    }
    
    // MARK: - Quick info panel
    private var quickInfoPanel: some View {
        HStack(spacing: 12) {
            VStack(spacing: 12) {
                DetailCard(title: "About Syver", subtitle: "What Syver does and why it helps you", system: "questionmark.circle.fill", isDark: isDark, destination: nil) {
                    homeVM.openOverview()
                }
                DetailCard(title: "Enable in Safari", subtitle: "Open Safari settings & enable extension", system: "safari.fill", isDark: isDark, destination: nil) {
                    homeVM.openSetup()
                }
                DetailCard(title: "Support", subtitle: "Contact us & send feedback", system: "envelope.circle.fill", isDark: isDark, destination: URL(string: "mailto:syver.apps@gmail.com")!, action: nil)
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.vertical, 6)
    }
    
    // MARK: - Features horizontal cards
    private var featuresSection: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Features")
                    .font(.title2.bold())
                    .foregroundColor(isDark ? .white : .black)
                Spacer()
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    FeatureCard(title: "Auto Scroll", subtitle: "Hands-free reading", icon: "arrow.down.to.line.compact", isDark: isDark) {
                        homeVM.openAutoScroll()
                    }
                    FeatureCard(title: "Content Blocker", subtitle: "Reduce ads & trackers", icon: "nosign.app", isDark: isDark){
                        homeVM.openContentBlocker()
                    }
                    FeatureCard(title: "Cookie Clicker", subtitle: "Auto-handle cookie banners", icon: "cursorarrow.click", isDark: isDark){
                        homeVM.openCookieClicker()
                    }
                    FeatureCard(title: "AI Summaries", subtitle: "Save & sync to iCloud", icon: "text.magnifyingglass", isDark: isDark){
                        homeVM.openAISummaries()
                    }
                }
                .padding(.vertical, 6)
            }
        }
        .padding(.top, 8)
    }
    
    // MARK: - OpenRouter section
    private var openRouterSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("OpenRouter")
                    .font(.title2.bold())
                    .foregroundColor(isDark ? .white : .black)
                Spacer()
            }
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                InfoTile(title: "About", subtitle: "How it works", isDark: isDark) {
                    homeVM.openORAbout()
                }
                InfoTile(title: "Visit Site", subtitle: "Open in browser", isDark: isDark) {
                    homeVM.openOpenRouterPage()
                }
                InfoTile(title: "Your Key", subtitle: "Manage API key", isDark: isDark) {
                    homeVM.openORAPIKey()
                }
                InfoTile(title: "Your Model", subtitle: homeVM.selectedModelName, isDark: isDark) {
                    homeVM.openORModel()
                }
            }
            
            DetailCard(title: "AI Summaries", subtitle: "Open saved content", system: "text.magnifyingglass", isDark: isDark, destination: nil) {
                homeVM.openAISummaries()
            }
        }
        .padding(.top, 8)
    }
    
    // MARK: - Models lazy horizontal strip with refresh button
    private var modelsStrip: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Available models")
                    .font(.headline)
                    .foregroundColor(isDark ? .white : .black)
                Spacer()
                // Refresh button
                Button {
                    Task {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        withAnimation(.easeInOut(duration: 0.8)) { rotation += 360 }
                        await homeVM.refreshModels()
                    }
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .rotationEffect(.degrees(rotation))
                }
                .buttonStyle(.borderless)
                .foregroundColor(isDark ? .gray : .black)
                .disabled(homeVM.isLoading) // prevent spamming
            }
            
            // State content
            contentForModelsState
                .frame(minHeight: 65)
                .animation(.easeInOut, value: homeVM.modelsState)
        }
    }
    
    // MARK: - Helpers
    @ViewBuilder
    private var contentForModelsState: some View {
        if !homeVM.models.isEmpty {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(homeVM.models, id: \.id) { model in
                        ModelChip(model: model, isFree: homeVM.isModelFree(model), isDark: isDark) {
                            homeVM.openOpenRouterModelSheet(model: model)
                        }
                    }
                }
                .padding(.vertical, 6)
                .opacity(homeVM.isLoading ? 0.6 : 1.0)
            }
        } else {
            switch homeVM.modelsState {
            case .idle:
                loadingView
            case .empty:
                emptyStatePlaceholder()
            case .error(let msg):
                errorPlaceholder(msg: msg)
            case .loaded:
                EmptyView() // should be caught by !isEmpty check above
            }
        }
    }
    
    // Subviews for states
    private var loadingView: some View {
        RoundedRectangle(cornerRadius: 18)
            .fill(isDark ? Color.black.opacity(0.2) : Color.black.opacity(0.06))
            .overlay(
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: isDark ? .white : .black))
            )
            .padding(.vertical, 6)
            .cornerRadius(18)
    }
    
    private func emptyStatePlaceholder() -> some View {
        HStack {
            Image(systemName: "tray")
            Text("No models found")
        }
        .font(.subheadline)
        .foregroundColor(.white)
        .frame(maxWidth: .infinity, alignment: .center)
        .padding()
        .background(isDark ? Color.black.opacity(0.2) : Color.black.opacity(0.06))
        .cornerRadius(18)
    }
    
    private func errorPlaceholder(msg: String) -> some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.orange)
            Text("Failed to load")
        }
        .font(.subheadline)
        .frame(maxWidth: .infinity)
        .padding()
        .background(isDark ? Color.black.opacity(0.2) : Color.black.opacity(0.06))
        .cornerRadius(18)
    }
    
    // Header action buttons helper
    private func headerIcon(_ name: String) -> some View {
        Image(systemName: name)
            .font(.title2)
            .foregroundColor(isDark ? Color(white: 0.75) : .black)
            .frame(width: 54, height: 54)
            .background { materialBackground }
    }
    
    // Reusable background used in header action buttons
    private var materialBackground: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(isDark ? .ultraThinMaterial : .ultraThickMaterial)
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
    
    let vm = {
        let vm = HomeViewModel(
            coordinator: PreviewCoordinator(),
            dataStoreService: DataStoreService(context: context),
            aiModelService: AIModelService(apiClient: APIClient()),
            cloudImportService: CloudImportService(),
            appReviewService: AppReviewService(),
            appConfigService: AppConfigService(apiClient: APIClient()),
            preferencesService: PreferencesService()
        )
        vm.hasAcceptedTerms = true
        return vm
    }()
    
    HomeView(homeVM: vm)
}
#endif
