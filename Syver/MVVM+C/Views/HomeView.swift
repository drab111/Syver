//
//  HomeView.swift
//  Syver
//
//  Created by Wiktor Drab on 21/11/2025.
//

import SwiftUI

struct HomeView: View {
    @StateObject var viewModel: HomeViewModel
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }

    var body: some View {
        ZStack {
            BackgroundView()
                .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    header
                    quickInfoPanel
                    featuresSection
                    openRouterSection
                    modelsStrip
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 40)
            }
        }
        .onAppear { viewModel.start() }
        .sheet(item: $viewModel.presentedSheet) { sheet in
            // placeholder dla przyszłych sheetów - być może będzie niepotrzebne
            switch sheet {
            default: EmptyView()
            }
        }
    }

    // Reusable background used in header action buttons
    @ViewBuilder
    private var materialBackground: some View {
        RoundedRectangle(cornerRadius: 10)
            .fill(isDark ? .ultraThinMaterial : .ultraThickMaterial)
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
                // quick actions
                ShareLink(
                    items: [URL(string: "https://apps.apple.com/app/syver/id6744258944?utm_source=share")!],
                    subject: Text("Syver"),
                    message: Text("Syver — Safari extension that makes your browsing faster, cleaner, and smarter."),
                    preview: { (_: URL) in
                        SharePreview("Syver", image: Image("SyverLogoBlack"))
                    }
                ) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.title2)
                        .foregroundColor(isDark ? Color(white: 0.75) : .black)
                        .frame(width: 54, height: 54)
                        .background { materialBackground }
                }

                Button {
                    viewModel.openAISettings()
                } label: {
                    Image(systemName: "info")
                        .font(.title2)
                        .foregroundColor(isDark ? Color(white: 0.75) : .black)
                        .frame(width: 54, height: 54)
                        .background { materialBackground }
                }

                Button {
                    viewModel.openSetup()
                } label: {
                    Image(systemName: "gearshape")
                        .font(.title2)
                        .foregroundColor(isDark ? Color(white: 0.75) : .black)
                        .frame(width: 54, height: 54)
                        .background { materialBackground }
                }
            }
        }
    }

    // MARK: - Quick info panel
    private var quickInfoPanel: some View {
        HStack(spacing: 12) {
            VStack(spacing: 12) {
                DetailCard(title: "About Syver", subtitle: "What Syver does and why it helps you", system: "questionmark.circle.fill", isDark: isDark) {
                    // placeholder
                }
                DetailCard(title: "Enable in Safari", subtitle: "Open Safari settings & enable extension", system: "safari.fill", isDark: isDark) {
                    // placeholder: open settings
                }
                DetailCard(title: "Support", subtitle: "Contact / Feedback", system: "envelope.circle.fill", isDark: isDark) {
                    // placeholder: open mail or support sheet
                }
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
                    FeatureCard(title: "Auto Scroll", subtitle: "Hands-free reading", icon: "arrow.down.to.line.compact", isDark: isDark)
                    FeatureCard(title: "Content Blocker", subtitle: "Block ads & trackers", icon: "nosign.app", isDark: isDark)
                    FeatureCard(title: "Cookie Clicker", subtitle: "Skip cookie pop-ups", icon: "cursorarrow.click", isDark: isDark)
                    FeatureCard(title: "AI Summaries", subtitle: "Save & sync to iCloud", icon: "text.magnifyingglass", isDark: isDark)
                }
                .padding(.vertical, 6)
            }
        }
        .padding(.top, 8)
    }

    // MARK: - OpenRouter section
    private var openRouterSection: some View {
        VStack(spacing: 6) {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("OpenRouter")
                        .font(.title2.bold())
                        .foregroundColor(isDark ? .white : .black)
                    Spacer()
                }
                
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    InfoTile(title: "About", subtitle: "How it works", height: 60, isDark: isDark) {
                        // action
                    }
                    InfoTile(title: "Visit Site", subtitle: "Open in browser", height: 60, isDark: isDark) {
                        // open openrouter website
                    }
                    InfoTile(title: "Your Key", subtitle: "Manage API key", height: 60, isDark: isDark) {
                        // action
                    }
                    InfoTile(title: "Your Model", subtitle: viewModel.selectedModelDisplay, height: 60, isDark: isDark) {
                        // open model picker
                        viewModel.openModelPicker()
                    }
                }
                .padding(.vertical, 6)
            }
            .padding(.top, 8)
            
            Divider()
            
            // Summaries CTA
            FeatureCard(title: "AI Summaries", subtitle: "Save & sync to iCloud", icon: "text.magnifyingglass", isDark: isDark)
        }
    }

    // MARK: - Models lazy horizontal strip with refresh button
    private var modelsStrip: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Available models")
                    .font(.headline)
                    .foregroundColor(isDark ? .white : .black)
                Spacer()
                // discreet refresh button
                Button {
                    viewModel.refreshModels(force: true)
                } label: { Image(systemName: "arrow.clockwise") }
                .buttonStyle(.borderless)
                .foregroundColor(isDark ? .gray : .black)
            }
            
            if viewModel.isLoading {
                RoundedRectangle(cornerRadius: 10)
                    .fill(isDark ? Color.black.opacity(0.2) : Color.black.opacity(0.06))
                    .frame(height: 65)
                    .overlay(
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: isDark ? .white : .black))
                    )
                    .padding(.vertical, 6)
                    .frame(maxWidth: .infinity, alignment: .center)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(viewModel.modelsPreview, id: \.id) { model in
                            ModelChip(modelName: model.name, isDark: isDark) {
                                // select model
                                viewModel.selectModel(id: model.id)
                            }
                        }
                    }
                    .padding(.vertical, 6)
                }
            }
        }
    }
}

// MARK: - Preview
struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        let factory = ViewModelFactory()
        let coordinator = AppCoordinator(vmFactory: factory)
        var vm = factory.makeHomeViewModel(coordinator: coordinator)
        vm.isLoading = false
        // Inject sample data for preview
        vm.modelsPreview = [
            ModelPreview(id: "m1", name: "GPT-5.1", slug: "openai/gpt-5.1"),
            ModelPreview(id: "m2", name: "Gemini 3 Pro", slug: "google/gemini-3-pro-preview"),
            ModelPreview(id: "m3", name: "DeepSeek v1", slug: "deepseek-ai/ds-v1")
        ]
        vm.selectedModelDisplay = "GPT-5.1"
        return HomeView(viewModel: vm)
            .preferredColorScheme(.light)
    }
}
