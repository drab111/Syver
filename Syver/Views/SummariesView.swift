//
//  SummariesView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct SummariesView: View {
    @ObservedObject var summariesVM: SummariesViewModel
    @FocusState private var isSearchFocused: Bool
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    
    var body: some View {
        ZStack {
            BackgroundView()
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header area
                VStack(spacing: 16) {
                    header
                    searchBar
                    categoryTabs
                    cloudUnavailableBanner
                    Divider()
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 10)
                
                // Scrollable content
                ScrollView(showsIndicators: false) {
                    summariesList
                        .padding(.top, 20)
                        .padding(.bottom, 40)
                        .padding(.horizontal, 16)
                }
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .navigationBarHidden(true)
        .onTapGesture { isSearchFocused = false }
        .alert("Sync Issue", isPresented: $summariesVM.showSyncErrorAlert) {
            Button("OK", role: .cancel) { UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
        } message: {
            Text("We couldn't sync with the cloud. Some of your latest summaries might not be visible. Please check your internet connection")
        }
        .task {
            await summariesVM.refreshCloudStatus()
            await summariesVM.loadSummaries(reset: true)
            await summariesVM.syncPendingSummaries()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                Task {
                    await summariesVM.refreshCloudStatus()
                    await summariesVM.syncPendingSummaries()
                }
            }
        }
    }
    
    // MARK: - Header
    private var header: some View {
        HStack {
            BackButton(isDark: isDark, action: summariesVM.goBack)
            
            Text("Your Summaries")
                .font(.largeTitle)
                .bold()
                .foregroundColor(isDark ? .white : .black)
                .padding(.leading, 8)
            
            Spacer()
            
            Button {
                Task {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    await summariesVM.createSummary()
                }
            } label: {
                Image(systemName: "plus")
                    .font(.title3)
                    .bold()
                    .foregroundColor(isDark ? .white : .black)
                    .frame(width: 44, height: 44)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.05))
                    )
            }
        }
    }
    
    // MARK: - Search Bar
    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("Search summaries...", text: $summariesVM.searchText)
                .textFieldStyle(.plain)
                .foregroundColor(isDark ? .white : .black)
                .focused($isSearchFocused)
                .textInputAutocapitalization(.never)
                .onSubmit { isSearchFocused = false }
                .onChange(of: summariesVM.searchText) { summariesVM.onSearchTextChanged() }
            
            if !summariesVM.searchText.isEmpty {
                Button { summariesVM.searchText = "" } label: {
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
    }
    
    // MARK: - Category Tabs
    private var categoryTabs: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(summariesVM.categories, id: \.self) { category in
                    Button {
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                        withAnimation { summariesVM.selectedCategory = category }
                        summariesVM.onCategoryChanged()
                    } label: {
                        Text(category)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .padding(.vertical, 8)
                            .padding(.horizontal, 16)
                            .background(
                                Capsule()
                                    .fill(summariesVM.selectedCategory == category ? Color(red: 0.40, green: 0.65, blue: 0.95) : (isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.05)))
                            )
                            .foregroundColor(summariesVM.selectedCategory == category ? .white : .gray)
                    }
                }
            }
        }
    }
    
    // MARK: - iCloud Banner
    @ViewBuilder
    private var cloudUnavailableBanner: some View {
        if !summariesVM.isCloudAvailable {
            HStack(spacing: 10) {
                Image(systemName: "icloud.slash")
                Text("iCloud is disabled. Summaries won’t sync and new ones from Safari may not appear")
                    .font(.caption)
            }
            .foregroundColor(.orange.opacity(0.8))
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .transition(.opacity)
        }
    }
    
    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 48))
                .foregroundColor(.gray)
            Text("No summaries found")
                .font(.headline)
                .foregroundColor(isDark ? .white : .black)
            Text("Summaries generated in Safari will appear here")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
    
    // MARK: - Summaries List
    @ViewBuilder
    private var summariesList: some View {
        if summariesVM.summaries.isEmpty && !summariesVM.isLoading {
            emptyState
                .padding(.top, 60)
        } else {
            LazyVStack(spacing: 12) {
                ForEach(summariesVM.summaries, id: \.id) { summary in
                    summaryRow(summary)
                }
                
                if summariesVM.canLoadMore {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 50)
                        .onAppear { // this will trigger when the user scrolls to the bottom
                            Task { await summariesVM.loadMoreContent() }
                        }
                }
            }
        }
    }
    
    // MARK: - Summary Row Component
    @ViewBuilder
    private func summaryRow(_ summary: Summary) -> some View {
        Button {
            UIImpactFeedbackGenerator(style: .soft).impactOccurred()
            summariesVM.openSummaryDetails(summary)
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                // Top row: category + date
                HStack {
                    Text(summary.category)
                        .font(.caption2)
                        .fontWeight(.bold)
                        .textCase(.uppercase)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(red: 0.40, green: 0.65, blue: 0.95).opacity(0.15))
                        .foregroundColor(Color(red: 0.40, green: 0.65, blue: 0.95))
                        .cornerRadius(6)
                    
                    Spacer()
                    
                    Text(summary.createdAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                // URL host
                if let host = URL(string: summary.url)?.host {
                    HStack(spacing: 4) {
                        Image(systemName: "link")
                            .font(.caption2)
                        Text(host)
                            .font(.caption)
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(isDark ? .white.opacity(0.8) : .black.opacity(0.7))
                }
                
                // Summary text preview
                Text(summary.text)
                    .font(.subheadline)
                    .foregroundColor(isDark ? Color(white: 0.8) : Color(white: 0.2))
                    .lineLimit(3)
                    .lineSpacing(2)
            }
            .padding(16)
            .background(glassBackground)
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .shadow(color: Color.black.opacity(isDark ? 0.3 : 0.05), radius: 10, x: 0, y: 5)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button(role: .destructive) {
                Task {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred();
                    await summariesVM.deleteSummary(summary)
                }
            } label: { Label("Delete Summary", systemImage: "trash.fill") }
        }
    }
    
    private var glassBackground: some View {
        ZStack {
            // Base frosted layer
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(isDark ? Color.white.opacity(0.06) : Color.white.opacity(0.6))
            
            // Existing glossy highlight
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(isDark ? 0.05 : 0.4),
                            Color.clear
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .blendMode(.overlay)
        }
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
    
    let vm = SummariesViewModel(
        coordinator: AppCoordinator(),
        dataStoreService: DataStoreService(context: context),
        cloudAvailabilityService: CloudAvailabilityService(),
        cloudImportService: CloudImportService()
    )
    
    return SummariesView(summariesVM: vm)
}
#endif
