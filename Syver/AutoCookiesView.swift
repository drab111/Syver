//
//  AutoCookiesView.swift
//  Syver
//
//  Created by Wiktor Drab on 12/07/2025.
//

//
//  AutoCookiesView.swift
//  Syver
//
//  Created by Wiktor Drab on 12/07/2025.
//

import SwiftUI

enum CookieActionType: String, Codable, CaseIterable {
    case accept
    case reject
}

struct CookieAction: Identifiable, Codable, Equatable {
    let id: UUID
    var type: CookieActionType

    init(id: UUID = UUID(), type: CookieActionType) {
        self.id = id
        self.type = type
    }
}

struct AutoCookiesView: View {
    @AppStorage("autoCookiesEnabled", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var isAutoCookiesEnabled: Bool = false
    
    @AppStorage("autoCookiesActions", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var autoCookiesActionsData: Data = Data()
    
    @AppStorage("autoCookiesClickCount", store: UserDefaults(suiteName: "group.com.drab.syver"))
    private var clickCount: Int = 0
    
    @State private var actions: [CookieAction] = []
    
    var body: some View {
        VStack(spacing: 10) {
            // Tytuł i ikona
            VStack(spacing: 12) {
                Image(systemName: "cursorarrow.click.badge.clock")
                    .font(.system(size: 48, weight: .medium))
                    .foregroundColor(.blue)
                Text("Cookie Clicker")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
            }
            .padding(.top, 40)
            
            SectionCard {
                Text("Settings")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                
                Toggle(isOn: $isAutoCookiesEnabled) {
                    Label("Enable Cookie Clicker", systemImage: "play.fill")
                        .foregroundColor(.white)
                }
                
                Section(footer: Text("""
            ⚠ This feature is experimental and may not work on all websites.
            """).font(.footnote).foregroundColor(.yellow)) {}
            }
            
            if isAutoCookiesEnabled {
                Form {
                    Section(header: Text("Click Action Priority")) {
                        if actions.isEmpty {
                            Text("No actions added yet.")
                                .foregroundColor(.secondary)
                        } else {
                            // Lista akcji z możliwością usuwania i przesuwania
                            List {
                                ForEach(actions) { action in
                                    label(for: action.type)
                                }
                                .onDelete(perform: deleteAction)
                                .onMove(perform: moveAction)
                            }
                            .environment(\.editMode, .constant(.active)) // pozwala przeciągać
                            .frame(maxHeight: CGFloat(actions.count * 44)) // automatyczna wysokość listy
                        }
                        
                        if !actions.contains(where: { $0.type == .accept }) {
                            Button("➕ Add Accept") {
                                addAction(.accept)
                            }
                        }
                        
                        if !actions.contains(where: { $0.type == .reject }) {
                            Button("➕ Add Reject") {
                                addAction(.reject)
                            }
                        }
                    }
                }
                .navigationTitle("Auto Cookies")
            }
            
            SectionCard {
                Text("Info")
                    .font(.title2.bold())
                    .foregroundColor(.white)
                
                Text("This feature tries to **automatically detect and click cookie banners** on websites.")
                    .font(.footnote)
                    .foregroundColor(.gray)
                
                Text("You can **add**, **remove**, or **rearrange actions** — the app will try them in order from top to bottom.")
                    .font(.footnote)
                    .foregroundColor(.gray)
                
                Text("The Accept action increases the chance of automatically handling more cookie banners.")
                    .font(.footnote)
                    .foregroundColor(.gray)
                
                Text("Since websites use different cookie banners, detection **might not always be successful**.")
                    .font(.footnote)
                    .foregroundColor(.gray)
            }
            
            SectionCard {
                HStack {
                    Text("Cookies clicked so far:")
                    Spacer()
                    Text("\(clickCount)")
                }
                .bold()
                .font(.footnote)
                .foregroundColor(.gray)
            }
            
            if !isAutoCookiesEnabled {
                Spacer()
            }
        }
        .preferredColorScheme(.dark)
        .withGradientBackground()
        .onAppear {
            loadActions()
        }
    }
    
    @ViewBuilder
    private func label(for type: CookieActionType) -> some View {
        switch type {
        case .accept:
            Label("Accept", systemImage: "checkmark.circle.fill")
                .foregroundColor(.blue)
        case .reject:
            Label("Reject", systemImage: "xmark.circle.fill")
                .foregroundColor(.blue)
        }
    }

    
    private func addAction(_ type: CookieActionType) {
        actions.append(CookieAction(type: type))
        saveActions()
    }
    
    private func deleteAction(at offsets: IndexSet) {
        for index in offsets {
            actions.remove(at: index)
        }
        saveActions()
    }
    
    private func moveAction(from source: IndexSet, to destination: Int) {
        actions.move(fromOffsets: source, toOffset: destination)
        saveActions()
    }
    
    private func saveActions() {
        do {
            autoCookiesActionsData = try JSONEncoder().encode(actions)
        } catch {
            print("Failed to save actions:", error.localizedDescription)
        }
    }
    
    private func loadActions() {
        do {
            actions = try JSONDecoder().decode([CookieAction].self, from: autoCookiesActionsData)
        } catch {
            actions = []
        }
    }
}

#Preview {
    AutoCookiesView()
}
