//
//  TagFormSheet.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI

/// Reusable form sheet for adding or editing a tag
struct TagFormSheet: View {
    let mode: TagMode
    let onSave: (String) -> Void
    let onCancel: () -> Void
    
    @State private var tagName: String
    @FocusState private var isTextFieldFocused: Bool
    
    init(mode: TagMode, onSave: @escaping (String) -> Void, onCancel: @escaping () -> Void) {
        self.mode = mode
        self.onSave = onSave
        self.onCancel = onCancel
        
        switch mode {
        case .add:
            _tagName = State(initialValue: "")
        case .edit(let tag):
            _tagName = State(initialValue: tag.name)
        }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(
                        String(localized: "Tag Name", comment: "Tag name text field placeholder"),
                        text: $tagName
                    )
                    .autocapitalization(.words)
                    .focused($isTextFieldFocused)
                } header: {
                    Text(String(localized: "Tag Details", comment: "Tag details section header"))
                }
            }
            .navigationTitle(mode.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "Cancel", comment: "Cancel button")) {
                        onCancel()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Save", comment: "Save button")) {
                        onSave(tagName)
                    }
                    .disabled(tagName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                isTextFieldFocused = true
            }
        }
    }
}

#Preview("Add Mode") {
    TagFormSheet(
        mode: .add,
        onSave: { _ in },
        onCancel: { }
    )
}

#Preview("Edit Mode") {
    let tag = Tag(name: "Sample Tag")
    return TagFormSheet(
        mode: .edit(tag),
        onSave: { _ in },
        onCancel: { }
    )
}

