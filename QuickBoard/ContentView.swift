//
//  ContentView.swift
//  QuickBoard
//
//  Created by Josh Winkelmann on 12/28/25.
//

import SwiftUI

struct ContentView: View {

    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var store: SnippetStore
    private let expander = TextExpander()

    @State private var newTrigger = ""
    @State private var newReplacement = ""
    @State private var insertMode: InsertMode = .type
    @State private var hasAccessibilityPermission: Bool = true
    @State private var isExpanderEnabled: Bool = false
    
   
    init() {
        let context = PersistenceController.shared.container.viewContext
        _store = StateObject(wrappedValue: SnippetStore(context: context))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("QuickBoard")
                .font(.title2)
                .bold()

            if !hasAccessibilityPermission {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Accessibility permission is required for QuickBoard to work.")
                        .foregroundColor(.red)
                        .font(.caption)

                    Button("Open Privacy & Security Settings") {
                        SystemSettingsLinks.openAccessibility()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            SystemSettingsLinks.openInputMonitoring()
                        }
                    }
                }
            }

            HStack {
                Button(isExpanderEnabled ? "Disable" : "Enable") {
                    if isExpanderEnabled {
                        expander.stop()
                        isExpanderEnabled = false
                    } else {
                        if AccessibilityPermission.isTrusted() {
                            expander.snippets = store.snippets
                            expander.start()
                            isExpanderEnabled = true
                        } else {
                            hasAccessibilityPermission = false
                            AccessibilityPermission.requestPrompt()
                        }
                    }
                }
                
                Spacer()
                
                Button("Quit") {
                    NSApp.terminate(nil)
                }
                
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                TextField("Trigger (e.g. tsk)", text: $newTrigger)

                TextEditor(text: $newReplacement)
                    .frame(height: 90)
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(.quaternary))
                
                HStack {
                    Picker("Insert As", selection: $insertMode) {
                        Text("Type").tag(InsertMode.type)
                        Text("Paste").tag(InsertMode.paste)
                    }
                    .pickerStyle(.segmented)
                    
                    Spacer()
                    
                    Button("Add") {
                        let t = newTrigger.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !t.isEmpty, !newReplacement.isEmpty else { return }
                        store.add(
                            trigger: t,
                            replacement: newReplacement,
                            insertMode: insertMode
                        )
                        expander.snippets = store.snippets
                        newTrigger = ""
                        newReplacement = ""
                    }
                    .keyboardShortcut(.defaultAction)

                    
                }
            }

            Divider()

            List {
                ForEach(store.snippets) { snip in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(snip.trigger).font(.headline)
                        Text(snip.replacement)
                            .font(.system(.caption, design: .monospaced))
                            .lineLimit(2)
                            .foregroundStyle(.secondary)
                    }
                    .contextMenu {
                        Button(role: .destructive) {
                            store.delete(snip)
                            expander.snippets = store.snippets
                        } label: {
                            Text("Delete")
                        }
                    }
                }
                .onDelete { indexSet in
                    indexSet.map { store.snippets[$0] }.forEach(store.delete)
                    expander.snippets = store.snippets
                }
            }
        }
        .padding(12)
        .frame(width: 360, height: 540)
        .onAppear {
            hasAccessibilityPermission = AccessibilityPermission.isTrusted()

            if hasAccessibilityPermission {
                expander.snippets = store.snippets
                expander.start()
                isExpanderEnabled = true
            } else {
                isExpanderEnabled = false
                AccessibilityPermission.requestPrompt()
            }
        }
    }
}

#Preview {
    ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
