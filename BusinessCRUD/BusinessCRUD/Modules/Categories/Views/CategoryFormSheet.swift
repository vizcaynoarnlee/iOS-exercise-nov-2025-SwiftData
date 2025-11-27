//
//  CategoryFormSheet.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI

/// Reusable form sheet for adding or editing a category
struct CategoryFormSheet: View {
    let mode: CategoryMode
    let onSave: (String) -> Void
    let onCancel: () -> Void
    
    @State private var categoryName: String
    @FocusState private var isTextFieldFocused: Bool
    
    init(mode: CategoryMode, onSave: @escaping (String) -> Void, onCancel: @escaping () -> Void) {
        self.mode = mode
        self.onSave = onSave
        self.onCancel = onCancel
        
        switch mode {
        case .add:
            _categoryName = State(initialValue: "")
        case .edit(let category):
            _categoryName = State(initialValue: category.name)
        }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(
                        String(localized: "Category Name", comment: "Category name text field placeholder"),
                        text: $categoryName
                    )
                    .autocapitalization(.words)
                    .focused($isTextFieldFocused)
                } header: {
                    Text(String(localized: "Category Details", comment: "Category details section header"))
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
                        onSave(categoryName)
                    }
                    .disabled(categoryName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                isTextFieldFocused = true
            }
        }
    }
}

#Preview("Add Mode") {
    CategoryFormSheet(
        mode: .add,
        onSave: { _ in },
        onCancel: { }
    )
}

#Preview("Edit Mode") {
    let category = Category(name: "Sample Category")
    return CategoryFormSheet(
        mode: .edit(category),
        onSave: { _ in },
        onCancel: { }
    )
}

