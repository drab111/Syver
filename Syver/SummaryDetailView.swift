//
//  SummaryDetailView.swift
//  Syver
//
//  Created by Wiktor Drab on 31/03/2025.
//

import SwiftUI

struct SummaryDetailView: View {
    let item: AISummaryItem
    @ObservedObject var summariesModel: AISummariesModel
    @Environment(\.presentationMode) private var presentationMode
    @State private var showDeleteConfirmation = false
    
    var body: some View {
        VStack(spacing: 30) {
            Text(item.url)
                .font(.headline)
                .foregroundColor(.white)
                .bold()
            
            ScrollView {
                Text(item.summary)
                    .padding()
                    .foregroundColor(.white)
            }
            .border(Color.gray.opacity(0.3))
            
            Button("Open in Safari") {
                if let urlObj = URL(string: item.url) {
                    UIApplication.shared.open(urlObj)
                }
            }
            
            Button("Remove Summary") {
                showDeleteConfirmation = true
            }
            .foregroundColor(.red)
            
            Spacer()
        }
        .padding()
        .navigationTitle("Summary Details")
        .navigationBarTitleDisplayMode(.inline)
        .withGradientBackground()
        .alert(isPresented: $showDeleteConfirmation) {
            Alert(
                title: Text("Delete Summary?"),
                message: Text("Are you sure you want to permanently remove this summary?"),
                primaryButton: .destructive(Text("Delete")) {
                    summariesModel.remove(item: item)
                    summariesModel.reloadFromDefaults()
                    presentationMode.wrappedValue.dismiss()
                },
                secondaryButton: .cancel()
            )
        }
    }
}
