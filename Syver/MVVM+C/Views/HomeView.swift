//
//  HomeView.swift
//  Syver
//
//  Created by Wiktor Drab on 21/11/2025.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @ObservedObject var viewModel: HomeViewModel
    @Environment(\.modelContext) private var context
    @Query(sort: \Summary.createdAt, order: .reverse) private var summaries: [Summary]
    
    var body: some View {
        VStack(spacing: 12) {
            Button("Add sample summary") {
                addSample()
            }
            
            List {
                ForEach(summaries) { s in
                    VStack(alignment: .leading) {
                        Text(s.url).font(.headline)
                        Text(s.category).font(.caption)
                        Text(s.text).lineLimit(2).font(.subheadline)
                    }
                }
            }
        }
        .padding()
        .onAppear {
            print("HomeView onAppear — summaries.count =", summaries.count)
        }
        .onChange(of: summaries.count) { newCount in
            print("Summaries changed — new count:", newCount)
        }
    }
    
    func addSample() {
        let sample = Summary(
            url: "https://example.com/\(UUID().uuidString.prefix(6))",
            text: "Przykładowe streszczenie wygenerowane do testów.",
            category: "Test",
            needsUpload: true
        )
        
        // wykonaj zapis w kontekście SwiftData tak, by zmiany zostały powiadomione poprawnie
        Task {
            context.insert(sample)
            do {
                try context.save()
                print("Saved sample (context.save succeeded)")
            } catch {
                print("Save error: \(error)")
            }
        }
    }
}

#Preview {
    // Preview musi mieć własny modelContainer — inaczej preview nie pokaże wpisów
    HomeView(viewModel: HomeViewModel(coordinator: AppCoordinator()))
        .modelContainer(for: [Summary.self, AIModel.self, AIModelCache.self])
}
