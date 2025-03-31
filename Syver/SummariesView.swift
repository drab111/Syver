//
//  SummariesView.swift
//  Syver
//
//  Created by Wiktor Drab on 31/03/2025.
//

import SwiftUI

struct SummariesView: View {
    @ObservedObject var summariesModel: AISummariesModel
    
    var body: some View {
        List {
            if summariesModel.aiSummaries.isEmpty {
                Text("You don’t have any summaries yet.")
                    .font(.callout)
                    .foregroundColor(.white)
                    .fontWeight(.medium)
                    .padding()
                    .listRowBackground(Color.clear)
            } else {
                ForEach(summariesModel.aiSummaries) { item in
                    NavigationLink(
                        destination: SummaryDetailView(item: item, summariesModel: summariesModel)
                    ) {
                        Text(item.url)
                            .lineLimit(1)
                            .font(.headline)
                            .foregroundColor(.white)
                    }
                    .listRowBackground(Color.clear)
                }
            }
        }
        .navigationTitle("Your Summaries")
        .listStyle(PlainListStyle())
        .background(Color.clear) // Tło listy
        .onAppear {
            if #available(iOS 16.0, *) {
                UITableView.appearance().backgroundColor = .clear
            }
        }
        .withGradientBackground()
    }
}

