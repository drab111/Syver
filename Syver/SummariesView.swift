//
//  SummariesView.swift
//  Syver
//
//  Created by Wiktor Drab on 31/03/2025.
//

import SwiftUI

struct SummariesView: View {
    @ObservedObject var summariesModel: AISummariesModel
    
    @AppStorage("selectedCategory", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var selectedCategory: String = "All"
    
    var filteredSummaries: [AISummaryItem] {
        if selectedCategory == "All" {
            return summariesModel.aiSummaries
        } else {
            return summariesModel.aiSummaries.filter { $0.label == selectedCategory }
        }
    }
    
    var categories: [String] {
        let allLabels = summariesModel.aiSummaries.map { $0.label }
        let unique = Set(allLabels)
        return ["All"] + unique.sorted()
    }
    
    var body: some View {
        VStack {
            Picker("Category", selection: $selectedCategory) {
                ForEach(categories, id: \.self) { category in
                    Text(category).tag(category)
                }
            }
            .pickerStyle(MenuPickerStyle())
            .padding(.horizontal)
            .padding(.top)
            
            List {
                if filteredSummaries.isEmpty {
                    Text("You don’t have any summaries yet.")
                        .font(.callout)
                        .foregroundColor(.white)
                        .fontWeight(.medium)
                        .padding()
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(filteredSummaries) { item in
                        NavigationLink(
                            destination: SummaryDetailView(item: item, summariesModel: summariesModel)
                        ) {
                            HStack {
                                Image(systemName: "link")
                                    .foregroundColor(.blue)

                                Text(prettifyURL(item.url))
                                    .lineLimit(1)
                                    .font(.headline)
                                    .foregroundColor(.white)
                            }
                        }
                        .listRowBackground(Color.clear)
                    }
                }
            }
            .listStyle(PlainListStyle())
        }
        .navigationTitle("Your Summaries")
        .background(Color.clear)
        .preferredColorScheme(.dark)
        .withGradientBackground()
        .onAppear() {
            validateSelectedCategory()
        }
        .onChange(of: summariesModel.aiSummaries) {
            validateSelectedCategory()
        }
    }
    
    private func validateSelectedCategory() {
        let allLabels = Set(summariesModel.aiSummaries.map { $0.label })
        if selectedCategory != "All" && !allLabels.contains(selectedCategory) {
            selectedCategory = "All"
        }
    }
    
    private func prettifyURL(_ urlString: String) -> String {
        guard let url = URL(string: urlString) else { return urlString }
        let host = url.host ?? ""
        let lastPath = url.pathComponents.last ?? ""
        return "\(host)/...\(lastPath.prefix(16))"
    }
}
