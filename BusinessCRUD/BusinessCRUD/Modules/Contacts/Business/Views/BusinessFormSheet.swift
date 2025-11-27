//
//  BusinessFormSheet.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI
import SwiftData

/// Reusable form sheet for adding or editing a business
struct BusinessFormSheet: View {
    let mode: BusinessMode
    let onSave: (String, String?, [Tag], [Category]) -> Void
    let onCancel: () -> Void
    
    @Query(sort: \Tag.name, order: .forward) private var allTags: [Tag]
    @Query(sort: \Category.name, order: .forward) private var allCategories: [Category]
    
    @State private var businessName: String
    @State private var businessEmail: String
    @State private var selectedTagIds: Set<UUID> = []
    @State private var selectedCategoryIds: Set<UUID> = []
    @State private var showingTagSelection = false
    @State private var showingCategorySelection = false
    @FocusState private var focusedField: Field?
    
    enum Field {
        case name
        case email
    }
    
    init(mode: BusinessMode, onSave: @escaping (String, String?, [Tag], [Category]) -> Void, onCancel: @escaping () -> Void) {
        self.mode = mode
        self.onSave = onSave
        self.onCancel = onCancel
        
        switch mode {
        case .add:
            _businessName = State(initialValue: "")
            _businessEmail = State(initialValue: "")
            _selectedTagIds = State(initialValue: [])
            _selectedCategoryIds = State(initialValue: [])
        case .edit(let business):
            _businessName = State(initialValue: business.name)
            _businessEmail = State(initialValue: business.email ?? "")
            _selectedTagIds = State(initialValue: Set(business.tags?.map { $0.id } ?? []))
            _selectedCategoryIds = State(initialValue: Set(business.categories?.map { $0.id } ?? []))
        }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(
                        String(localized: "Business Name", comment: "Business name text field placeholder"),
                        text: $businessName
                    )
                    .autocapitalization(.words)
                    .focused($focusedField, equals: .name)
                    
                    TextField(
                        String(localized: "Email", comment: "Email text field placeholder"),
                        text: $businessEmail
                    )
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .autocorrectionDisabled()
                    .focused($focusedField, equals: .email)
                } header: {
                    Text(String(localized: "Business Details", comment: "Business details section header"))
                }
                
                Section {
                    NavigationLink {
                        TagSelectionView(selectedTags: $selectedTagIds)
                    } label: {
                        HStack {
                            Text(String(localized: "Tags", comment: "Tags section label"))
                            Spacer()
                            if selectedTagIds.isEmpty {
                                Text(String(localized: "None", comment: "None selected"))
                                    .foregroundColor(.secondary)
                            } else {
                                Text("\(selectedTagIds.count)")
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                } header: {
                    Text(String(localized: "Tags", comment: "Tags section header"))
                } footer: {
                    if !selectedTagIds.isEmpty {
                        let selectedTagNames = allTags
                            .filter { selectedTagIds.contains($0.id) }
                            .map { $0.name }
                            .joined(separator: ", ")
                        Text(selectedTagNames)
                            .font(.caption)
                    }
                }
                
                Section {
                    NavigationLink {
                        CategorySelectionView(selectedCategories: $selectedCategoryIds)
                    } label: {
                        HStack {
                            Text(String(localized: "Categories", comment: "Categories section label"))
                            Spacer()
                            if selectedCategoryIds.isEmpty {
                                Text(String(localized: "None", comment: "None selected"))
                                    .foregroundColor(.secondary)
                            } else {
                                Text("\(selectedCategoryIds.count)")
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                } header: {
                    Text(String(localized: "Categories", comment: "Categories section header"))
                } footer: {
                    if !selectedCategoryIds.isEmpty {
                        let selectedCategoryNames = allCategories
                            .filter { selectedCategoryIds.contains($0.id) }
                            .map { $0.name }
                            .joined(separator: ", ")
                        Text(selectedCategoryNames)
                            .font(.caption)
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "Cancel", comment: "Cancel button")) {
                        onCancel()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Save", comment: "Save button")) {
                        let email = businessEmail.trimmingCharacters(in: .whitespacesAndNewlines)
                        let selectedTags = allTags.filter { selectedTagIds.contains($0.id) }
                        let selectedCategories = allCategories.filter { selectedCategoryIds.contains($0.id) }
                        onSave(businessName, email.isEmpty ? nil : email, selectedTags, selectedCategories)
                    }
                    .disabled(businessName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                focusedField = .name
            }
            .navigationTitle(mode.title)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview("Add Mode") {
    BusinessFormSheet(
        mode: .add,
        onSave: { _, _, _, _ in },
        onCancel: { }
    )
    .modelContainer(for: [Business.self, Tag.self, Category.self], inMemory: true)
}

#Preview("Edit Mode") {
    let business = Business(name: "Sample Business", email: "sample@example.com")
    return BusinessFormSheet(
        mode: .edit(business),
        onSave: { _, _, _, _ in },
        onCancel: { }
    )
    .modelContainer(for: [Business.self, Tag.self, Category.self], inMemory: true)
}

