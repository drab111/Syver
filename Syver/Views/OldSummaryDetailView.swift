//
//  SummaryDetailView.swift
//  Syver
//
//  Created by Wiktor Drab on 31/03/2025.
//
/*
import SwiftUI

struct SummaryDetailView: View {
    let item: AISummaryItem
    @ObservedObject var summariesModel: AISummariesModel
    @Environment(\.presentationMode) private var presentationMode
    @State private var showDeleteConfirmation = false
    @State private var isEditing = false
    @State private var editedText: String
    @State private var currentSummary: String
    @State private var showOperationErrorAlert = false
    @State private var operationErrorMessage: String = ""
    @State private var selectedLabel: String
    let labelOptions = ["Business", "Health", "Lifestyle", "No Content", "Politics", "Science", "Sports", "Technology", "Unknown"]

    init(item: AISummaryItem, summariesModel: AISummariesModel) {
        self.item = item
        self.summariesModel = summariesModel
        _editedText = State(initialValue: item.summary)
        _currentSummary = State(initialValue: item.summary)
        _selectedLabel = State(initialValue: item.label)
    }

    var body: some View {
        VStack(spacing: 15) {
            if isEditing {
                Picker("Category", selection: $selectedLabel) {
                    ForEach(labelOptions, id: \.self) { label in
                        Text(label)
                    }
                }
                .pickerStyle(.wheel)
                .frame(height: 100)
                .clipped()
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color.black.opacity(0.2))
                )
                .padding(.bottom, 1)
                .padding([.top, .leading, .trailing], 0)
            } else {
                Text(selectedLabel)
                    .font(.system(size: 21))
                    .foregroundColor(.gray)
                    .frame(height: 100)
                    .frame(maxWidth: .infinity)
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.black.opacity(0.2))
                    )
                    .clipped()
                    .padding(.bottom, 1)
                    .padding([.top, .leading, .trailing], 0)
            }

            // Pole tekstowe do edycji
            if isEditing {
                TextEditor(text: $editedText)
                    .foregroundColor(.white)
                    .padding()
                    .border(Color.gray.opacity(0.3))
                    .frame(minHeight: 200)
            } else {
                // Jeżeli nie edytujemy to pokazujemy normalny tekst
                ScrollView {
                    Text(currentSummary)
                        .padding()
                        .foregroundColor(.white)
                        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 200, alignment: .topLeading)
                }
                .border(Color.gray.opacity(0.3))
            }

            VStack(spacing: 15) {
                if isEditing {
                    Button("Save Changes") {
                        summariesModel.update(item: item, newSummary: editedText, newLabel: selectedLabel) { error in
                            if let error = error {
                                operationErrorMessage = error.localizedDescription
                                showOperationErrorAlert = true
                            } else {
                                currentSummary = editedText
                                isEditing = false
                                summariesModel.loadFromiCloud()
                            }
                        }
                    }
                    .foregroundColor(.green)
                }
                
                Button(isEditing ? "Cancel Editing" : "Edit Summary") {
                    isEditing.toggle()
                    if !isEditing {
                        editedText = item.summary
                        selectedLabel = item.label
                    }
                }
                .foregroundColor(.blue)
                
                Button("Remove Summary") {
                    showDeleteConfirmation = true
                }
                .foregroundColor(.red)

            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.black.opacity(0.2))
            )
            .padding(.horizontal, 20)

            Divider().padding(.vertical)

            if !isEditing {
                HStack {
                    Image(systemName: "link")
                        .foregroundColor(.blue)
                    
                    Text(item.url)
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .truncationMode(.middle)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.white.opacity(0.1))
                )
                .padding(.horizontal)
                
                Button(action: {
                    if let url = URL(string: item.url) {
                        UIApplication.shared.open(url)
                    }
                }) {
                    Text("Open in Safari")
                        .font(.headline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.blue)
                        )
                }
            }

            Spacer()
        }
        .padding()
        .safeAreaInset(edge: .top, spacing: 0) {
            Color.clear.frame(height: 20)
        }
        .navigationTitle("Summary Details")
        .navigationBarTitleDisplayMode(.inline)
        .preferredColorScheme(.dark)
        .withGradientBackground()
        .alert(isPresented: $showDeleteConfirmation) {
            Alert(
                title: Text("Delete Summary?"),
                message: Text("Are you sure you want to permanently remove this summary?"),
                primaryButton: .destructive(Text("Delete")) {
                    summariesModel.remove(item: item) { error in
                        if let error = error {
                            operationErrorMessage = error.localizedDescription
                            showOperationErrorAlert = true
                        } else {
                            summariesModel.loadFromiCloud()
                            presentationMode.wrappedValue.dismiss() // Wracamy do poprzedniego widoku
                        }
                    }
                },
                secondaryButton: .cancel()
            )
        }
        .alert("Error", isPresented: $showOperationErrorAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(operationErrorMessage)
        }
    }
}
*/
