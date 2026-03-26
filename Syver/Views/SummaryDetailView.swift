//
//  SummaryDetailView.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

struct SummaryDetailView: View {
    @ObservedObject var detailsVM: SummaryDetailViewModel
    
    private enum FocusField { case urlField, contentEditor }
    @FocusState private var focusedField: FocusField?
    @Environment(\.colorScheme) private var colorScheme
    private var isDark: Bool { colorScheme == .dark }
    
    var body: some View {
        ZStack {
            BackgroundView()
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                header
                    .padding(.horizontal, 16)
                    .padding(.top, 20)
                    .padding(.bottom, 10)
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        metadataSection
                        contentSection
                        Spacer(minLength: 40)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 20)
                }
            }
            .ignoresSafeArea(edges: .bottom)
        }
        .navigationBarHidden(true)
        .onTapGesture {
            if detailsVM.isEditing { focusedField = nil }
        }
        .alert(item: $detailsVM.activeAlert) { alert in
            switch alert {
            case .cancelEditing:
                return Alert(
                    title: Text("Cancel Editing?"),
                    message: Text("Unsaved changes will be discarded"),
                    primaryButton: .destructive(Text("Discard Changes")) {
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                        detailsVM.confirmCancelation()
                    },
                    secondaryButton: .cancel(Text("Continue Editing"))
                )
            case .deleteSummary:
                return Alert(
                    title: Text("Delete Summary?"),
                    message: Text("This action cannot be undone"),
                    primaryButton: .destructive(Text("Delete")) {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        Task { await detailsVM.deleteSummary() }
                    },
                    secondaryButton: .cancel()
                )
            }
        }
    }
    
    // MARK: - Header
    private var header: some View {
        HStack {
            BackButton(isDark: isDark, action: detailsVM.goBack)
            
            Text(detailsVM.isEditing ? "Edit" : "View")
                .font(.largeTitle)
                .bold()
                .foregroundColor(isDark ? .white : .black)
                .padding(.leading, 8)
                .id(detailsVM.isEditing)
                .transition(.opacity.combined(with: .scale))
                .animation(.easeInOut, value: detailsVM.isEditing)
            
            Spacer()
            
            // Edit / done controls
            if detailsVM.isEditing {
                HStack(spacing: 12) {
                    Button("Cancel") { detailsVM.toggleEditMode() }
                        .foregroundColor(isDark ? .gray : Color(white: 0.3))
                        .font(.subheadline)
                    
                    Button {
                        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        Task { await detailsVM.saveChanges() }
                    } label: {
                        Text("Save")
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(detailsVM.isUrlValid ? Color(red: 0.40, green: 0.65, blue: 0.95) : .gray))
                    }
                    .disabled(!detailsVM.isUrlValid)
                }
                .transition(.move(edge: .trailing).combined(with: .opacity))
            } else {
                Button {
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    detailsVM.activeAlert = .deleteSummary
                } label: {
                    Image(systemName: "trash.fill")
                        .font(.title3)
                        .bold()
                        .foregroundColor(isDark ? .white : .black)
                        .frame(width: 44, height: 44)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.05))
                        )
                }
                .transition(.scale.combined(with: .opacity))
                
                Button {
                    UIImpactFeedbackGenerator(style: .soft).impactOccurred()
                    detailsVM.toggleEditMode()
                } label: {
                    Image(systemName: "pencil")
                        .font(.title3)
                        .bold()
                        .foregroundColor(isDark ? .white : .black)
                        .frame(width: 44, height: 44)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(isDark ? Color.white.opacity(0.05) : Color.black.opacity(0.05))
                        )
                }
                .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(), value: detailsVM.isEditing)
    }
    
    // MARK: - Metadata Section
    private var metadataSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            // URL button
            if detailsVM.isEditing {
                HStack {
                    Image(systemName: detailsVM.isUrlValid ? "link" : "exclamationmark.triangle.fill")
                        .foregroundColor(detailsVM.isUrlValid ? .blue : .orange.opacity(0.8))
                    
                    TextField("https://...", text: Binding(
                        get: { detailsVM.editedURL },
                        set: { detailsVM.onURLChanged($0) }
                    ))
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .disableAutocorrection(true)
                        .foregroundColor(.blue)
                        .font(.subheadline)
                        .focused($focusedField, equals: .urlField)
                    
                    if !detailsVM.editedURL.isEmpty {
                        Button {
                            detailsVM.editedURL = ""
                            detailsVM.validateURL()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.blue.opacity(0.6))
                        }
                    }
                }
                .padding(12)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
                .transition(.opacity.combined(with: .scale(scale: 0.98, anchor: .leading)))
                
            } else {
                Button { UIImpactFeedbackGenerator(style: .soft).impactOccurred(); detailsVM.openOriginalURL() } label: {
                    HStack {
                        Image(systemName: "safari")
                            .foregroundColor(.blue)
                        
                        Text(detailsVM.hostName)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.blue)
                            .lineLimit(1)
                        
                        Spacer()
                        
                        Image(systemName: "arrow.up.right")
                            .font(.caption)
                            .foregroundColor(.blue.opacity(0.6))
                    }
                    .padding(12)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)
                }
                .buttonStyle(.plain)
                .transition(.opacity.combined(with: .scale(scale: 0.98, anchor: .leading)))
            }
            
            Divider().overlay(isDark ? Color.white.opacity(0.1) : Color.black.opacity(0.1))
            
            // Date & category picker
            HStack {
                // Date
                HStack(spacing: 6) {
                    Image(systemName: "calendar")
                        .foregroundColor(.gray)
                    Text(detailsVM.formattedDate)
                        .foregroundColor(isDark ? .white.opacity(0.8) : .black.opacity(0.7))
                }
                .font(.caption)
                
                Spacer()
                
                // Category
                if detailsVM.isEditing {
                    Menu {
                        ForEach(detailsVM.categories, id: \.self) { category in
                            Button { detailsVM.editedCategory = category } label: {
                                if detailsVM.editedCategory == category {
                                    Label(category, systemImage: "checkmark")
                                } else { Text(category) }
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(detailsVM.editedCategory)
                            Image(systemName: "chevron.down")
                                .font(.caption2)
                        }
                        .font(.caption)
                        .fontWeight(.bold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .foregroundColor(isDark ? .gray : Color(white: 0.3))
                        .background(RoundedRectangle(cornerRadius: 12)
                            .fill(isDark ? Color.black.opacity(0.2) : Color.black.opacity(0.06)))
                    }
                    .transition(.scale.combined(with: .opacity))
                } else {
                    Text(detailsVM.summary.category)
                        .font(.caption2)
                        .fontWeight(.bold)
                        .textCase(.uppercase)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(red: 0.40, green: 0.65, blue: 0.95).opacity(0.15))
                        .foregroundColor(Color(red: 0.40, green: 0.65, blue: 0.95))
                        .cornerRadius(6)
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .padding(16)
        .background(glassBackground)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }
    
    // MARK: - Content Section
    private var contentSection: some View {
        ZStack(alignment: .topLeading) {
            // Background container
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(isDark ? Color.black.opacity(0.2) : Color.white.opacity(0.5))
                .overlay(
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(
                            detailsVM.isEditing ? Color(red: 0.40, green: 0.65, blue: 0.95) : Color.white.opacity(isDark ? 0.05 : 0.4),
                            lineWidth: detailsVM.isEditing ? 1.2 : 1
                        )
                )
            
            // Content
            if detailsVM.isEditing {
                ZStack(alignment: .topLeading) {
                    if detailsVM.editedText.isEmpty {
                        Text("Enter summary...")
                            .foregroundColor(.gray)
                            .padding(.horizontal, 20)
                            .padding(.top, 22)
                    }
                    
                    TextEditor(text: $detailsVM.editedText)
                        .font(.body)
                        .lineSpacing(6)
                        .focused($focusedField, equals: .contentEditor)
                        .scrollContentBackground(.hidden) // remove default white background
                        .padding(16)
                        .frame(minHeight: 300)
                        .cornerRadius(18)
                        .accessibilityLabel("Summary editor")
                }
            } else {
                Text(detailsVM.summary.text)
                    .font(.body)
                    .lineSpacing(6)
                    .foregroundColor(isDark ? .white.opacity(0.8) : .black.opacity(0.8))
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .textSelection(.enabled) // allow user to copy text in read mode
                    .cornerRadius(18)
                    .accessibilityLabel("Summary view")
            }
        }
        .animation(.easeInOut(duration: 0.2), value: detailsVM.isEditing)
    }
    
    // MARK: - Helper Styles
    private var glassBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(isDark ? Color.white.opacity(0.06) : Color.white.opacity(0.6))
            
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
    
    let vm = SummaryDetailViewModel(
        coordinator: PreviewCoordinator(),
        summary: Summary(),
        dataStoreService: DataStoreService(context: context)
    )
    
    return SummaryDetailView(detailsVM: vm)
}
#endif
