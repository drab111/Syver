//
//  SummaryDetailViewModel.swift
//  Syver
//
//  Created by Wiktor Drab on 26/11/2025.
//

import SwiftUI

@MainActor
final class SummaryDetailViewModel: ObservableObject {
    // MARK: - Alerts
    enum ActiveAlert: Identifiable {
        case cancelEditing, deleteSummary
        
        var id: Int {
            switch self {
            case .cancelEditing: return 1
            case .deleteSummary: return 2
            }
        }
    }
    
    // MARK: - Properties
    let summary: Summary
    
    // Edit State
    @Published var isEditing: Bool = false
    @Published var editedURL: String = ""
    @Published var editedText: String = ""
    @Published var editedCategory: String = ""
    @Published var isUrlValid: Bool = true
    @Published var activeAlert: ActiveAlert?
    
    // Other
    private var shouldPopOnCancel: Bool = false
    let categories = SummaryCategory.allCases.map { $0.rawValue }
    
    // MARK: - Dependencies
    private weak var coordinator: AppCoordinating?
    private let dataStoreService: DataStoreServiceProtocol
    
    init(coordinator: AppCoordinating, summary: Summary, dataStoreService: DataStoreServiceProtocol) {
        self.coordinator = coordinator
        self.summary = summary
        self.dataStoreService = dataStoreService
        
        // Initialize temp values
        editedURL = summary.url
        editedText = summary.text
        editedCategory = summary.category
    }
    
    // MARK: - Actions
    func toggleEditMode() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            if isEditing { // cancelation
                shouldPopOnCancel = false
                activeAlert = .cancelEditing
            } else { // editing
                isEditing = true
                resetTempValues()
            }
        }
    }
    
    func confirmCancelation() {
        withAnimation {
            isEditing = false
            isUrlValid = true
            resetTempValues()
        }
        activeAlert = nil
        
        if shouldPopOnCancel {
            coordinator?.pop()
        }
    }
    
    func onURLChanged(_ newValue: String) {
        editedURL = newValue
        validateURL()
    }
    
    func validateURL() {
        // Check if anything was entered at all
        let trimmed = editedURL.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            isUrlValid = false
            return
        }
        
        // Check if the string creates a valid URL (no illegal characters)
        guard let url = URL(string: trimmed) else {
            isUrlValid = false
            return
        }
        
        // Check if it has a host and if it has scheme (http/https)
        // If there is no scheme, we consider it "potentially valid" because we will fix it on save
        if url.host != nil || (trimmed.contains(".") && !trimmed.contains(" ")) {
            isUrlValid = true
        } else { isUrlValid = false }
    }
    
    func saveChanges() async {
        var finalURLString = editedURL.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if !finalURLString.lowercased().hasPrefix("http://") && !finalURLString.lowercased().hasPrefix("https://") {
            finalURLString = "https://\(finalURLString)"
        }
        
        guard let finalURL = URL(string: finalURLString), finalURL.host != nil else {
            isUrlValid = false
            return
        }
        
        if (try? await dataStoreService.updateSummary(summary, url: finalURLString, text: editedText, category: editedCategory)) != nil {
            withAnimation { isEditing = false }
        }
    }
    
    func deleteSummary() async {
        try? await dataStoreService.deleteSummary(summary)
        coordinator?.pop()
    }
    
    // MARK: - Navigation
    func openOriginalURL() {
        guard let url = URL(string: summary.url) else { return }
        coordinator?.presentSheet(.safari(url))
    }
    
    func goBack() {
        if isEditing {
            shouldPopOnCancel = true
            activeAlert = .cancelEditing
        } else { coordinator?.pop() }
    }
    
    // MARK: - Helpers
    func resetTempValues() {
        editedURL = summary.url
        editedText = summary.text
        editedCategory = summary.category
    }
    
    var formattedDate: String { summary.createdAt.formatted(date: .long, time: .shortened) }
    
    var hostName: String { URL(string: summary.url)?.host ?? summary.url }
}
