//
//  PersonFormSheet.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI
import SwiftData

/// Reusable form sheet for adding or editing a person
struct PersonFormSheet: View {
    let mode: PersonMode
    let onSave: (String, String, String?, String?, Business?, [Tag]) -> Void
    let onCancel: () -> Void
    
    @Query(sort: \Tag.name, order: .forward) private var allTags: [Tag]
    @Query(sort: \Business.name, order: .forward) private var allBusinesses: [Business]
    
    @State private var firstName: String
    @State private var lastName: String
    @State private var email: String
    @State private var phone: String
    @State private var selectedBusinessId: UUID?
    @State private var selectedTagIds: Set<UUID> = []
    @FocusState private var focusedField: Field?
    
    enum Field {
        case firstName
        case lastName
        case email
        case phone
    }
    
    init(
        mode: PersonMode,
        onSave: @escaping (String, String, String?, String?, Business?, [Tag]) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.mode = mode
        self.onSave = onSave
        self.onCancel = onCancel
        
        switch mode {
        case .add:
            _firstName = State(initialValue: "")
            _lastName = State(initialValue: "")
            _email = State(initialValue: "")
            _phone = State(initialValue: "")
            _selectedBusinessId = State(initialValue: nil)
            _selectedTagIds = State(initialValue: [])
        case .edit(let person):
            _firstName = State(initialValue: person.firstName)
            _lastName = State(initialValue: person.lastName)
            _email = State(initialValue: person.email ?? "")
            _phone = State(initialValue: person.phone ?? "")
            _selectedBusinessId = State(initialValue: person.business?.id)
            _selectedTagIds = State(initialValue: Set(person.tags?.map { $0.id } ?? []))
        }
    }
    
    private var selectedBusiness: Business? {
        guard let selectedBusinessId = selectedBusinessId else {
            return nil
        }
        return allBusinesses.first { $0.id == selectedBusinessId }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(
                        String(localized: "First Name", comment: "First name text field placeholder"),
                        text: $firstName
                    )
                    .autocapitalization(.words)
                    .focused($focusedField, equals: .firstName)
                    
                    TextField(
                        String(localized: "Last Name", comment: "Last name text field placeholder"),
                        text: $lastName
                    )
                    .autocapitalization(.words)
                    .focused($focusedField, equals: .lastName)
                    
                    TextField(
                        String(localized: "Email", comment: "Email text field placeholder"),
                        text: $email
                    )
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .autocorrectionDisabled()
                    .focused($focusedField, equals: .email)
                    
                    TextField(
                        String(localized: "Phone", comment: "Phone text field placeholder"),
                        text: $phone
                    )
                    .keyboardType(.phonePad)
                    .focused($focusedField, equals: .phone)
                } header: {
                    Text(String(localized: "Person Details", comment: "Person details section header"))
                }
                
                Section {
                    NavigationLink {
                        BusinessSelectionView(selectedBusinessId: $selectedBusinessId)
                    } label: {
                        HStack {
                            Text(String(localized: "Business", comment: "Business section label"))
                            Spacer()
                            if let selectedBusiness = selectedBusiness {
                                Text(selectedBusiness.name)
                                    .foregroundColor(.secondary)
                            } else {
                                Text(String(localized: "None", comment: "None selected"))
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                } header: {
                    Text(String(localized: "Business", comment: "Business section header"))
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
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "Cancel", comment: "Cancel button")) {
                        onCancel()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Save", comment: "Save button")) {
                        let emailValue = email.trimmingCharacters(in: .whitespacesAndNewlines)
                        let phoneValue = phone.trimmingCharacters(in: .whitespacesAndNewlines)
                        let selectedTags = allTags.filter { selectedTagIds.contains($0.id) }
                        onSave(
                            firstName,
                            lastName,
                            emailValue.isEmpty ? nil : emailValue,
                            phoneValue.isEmpty ? nil : phoneValue,
                            selectedBusiness,
                            selectedTags
                        )
                    }
                    .disabled(
                        firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                        lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    )
                }
            }
            .onAppear {
                focusedField = .firstName
            }
            .navigationTitle(mode.title)
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview("Add Mode") {
    PersonFormSheet(
        mode: .add,
        onSave: { _, _, _, _, _, _ in },
        onCancel: { }
    )
    .modelContainer(for: [Person.self, Business.self, Tag.self], inMemory: true)
}

#Preview("Edit Mode") {
    let person = Person(firstName: "John", lastName: "Doe", email: "john@example.com")
    return PersonFormSheet(
        mode: .edit(person),
        onSave: { _, _, _, _, _, _ in },
        onCancel: { }
    )
    .modelContainer(for: [Person.self, Business.self, Tag.self], inMemory: true)
}

