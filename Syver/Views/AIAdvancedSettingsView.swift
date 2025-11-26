//
//  AIAdvancedSettingsView.swift
//  Syver
//
//  Created by Wiktor Drab on 15/07/2025.
//
/*
import SwiftUI

struct AIAdvancedSettingsView: View {
    @AppStorage("aiSummarizationModel", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var modelName: String = ""

    private let defaultModel = "deepseek/deepseek-chat-v3.1:free"
    
    @FocusState private var isTextFieldFocused: Bool
    @State private var tempModelName: String = ""

    var body: some View {
        
        VStack(spacing: 24) {
            // Ikona i tytuł
            VStack(spacing: 12) {
                Image(systemName: "gearshape.2.fill")
                    .font(.system(size: 48))
                    .foregroundColor(.blue)
                Text("Advanced Settings")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
            }
            .padding(.top, 40)
            
            // Sekcja informacyjna
            SectionCard {
                Text("Info")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                
                Text("""
You can override the default AI model used for generating summaries by entering any OpenRouter-compatible model name.

The default is:
**\(defaultModel)**

If you enter a paid model, make sure your API key has access to it and sufficient credits.
""")
                .font(.footnote)
                .foregroundColor(.gray)
            }
            
            // Sekcja edycji modelu
            SectionCard {
                Text("Custom Model")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                
                VStack(spacing: 12) {
                    TextField("Enter model name...", text: $tempModelName)
                        .focused($isTextFieldFocused)
                        .submitLabel(.done)
                        .onSubmit(saveModel)
                        .padding(10)
                        .background(Color.white.opacity(0.1))
                        .cornerRadius(10)
                        .foregroundColor(.white)
                    
                    Button(action: {
                        saveModel()
                        isTextFieldFocused = false
                    }) {
                        Text("Save Model")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(RoundedRectangle(cornerRadius: 12).fill(Color.blue))
                    }
                }
                
                // Pokaż aktualny model
                VStack(alignment: .leading, spacing: 6) {
                    Text("Current model:")
                        .foregroundColor(.gray)
                        .font(.footnote)
                    Text(modelName.isEmpty ? defaultModel : modelName)
                        .foregroundColor(.white)
                        .font(.callout)
                        .bold()
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                .padding(.top, 8)
            }
            
            Spacer()
        }
        .onTapGesture {
            isTextFieldFocused = false
        }
        .onAppear {
            tempModelName = modelName.isEmpty ? defaultModel : modelName
        }
        .padding()
        .preferredColorScheme(.dark)
        .withGradientBackground()
    }

    private func saveModel() {
        let trimmed = tempModelName.trimmingCharacters(in: .whitespacesAndNewlines)
        modelName = trimmed.isEmpty ? defaultModel : trimmed
        tempModelName = modelName
    }
}

#Preview {
    AIAdvancedSettingsView()
}
*/
