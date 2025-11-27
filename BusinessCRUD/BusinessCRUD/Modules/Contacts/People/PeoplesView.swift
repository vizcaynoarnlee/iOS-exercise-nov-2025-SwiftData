//
//  PeoplesView.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI
import SwiftData

struct PeoplesView: View {
    @Query(sort: \Person.lastName, order: .forward) private var people: [Person]
    let viewModel: PersonListViewModel
    @State private var showingAddPersonForm = false
    @State private var editingPerson: Person?
    @State private var errorMessage: String?
    @State private var showingError = false
    
    var body: some View {
        Group {
            if people.isEmpty {
                EmptyStateView(
                    icon: "person",
                    title: String(localized: "No People", comment: "Empty state title for people"),
                    message: String(localized: "Tap the + button to add a person", comment: "Empty state message for people")
                )
            } else {
                List {
                    ForEach(people) { person in
                        PeopleRowView(person: person)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                editingPerson = person
                            }
                    }
                    .onDelete(perform: deletePeople)
                }
            }
        }
        .sheet(item: $editingPerson) { person in
            PersonFormSheet(
                mode: .edit(person),
                onSave: { firstName, lastName, email, phone, business, tags in
                    handlePersonSave(firstName, lastName, email, phone, business, tags, person: person)
                },
                onCancel: {
                    editingPerson = nil
                }
            )
        }
        .sheet(isPresented: $showingAddPersonForm) {
            PersonFormSheet(
                mode: .add,
                onSave: { firstName, lastName, email, phone, business, tags in
                    handlePersonSave(firstName, lastName, email, phone, business, tags, person: nil)
                },
                onCancel: {
                    showingAddPersonForm = false
                }
            )
        }
        .errorAlert(errorMessage: $errorMessage, isPresented: $showingError)
    }
    
    private func handlePersonSave(
        _ firstName: String,
        _ lastName: String,
        _ email: String?,
        _ phone: String?,
        _ business: Business?,
        _ tags: [Tag],
        person: Person?
    ) {
        let success: Bool
        
        if let person = person {
            // Edit mode
            success = viewModel.updatePerson(
                person,
                firstName: firstName,
                lastName: lastName,
                email: email,
                phone: phone,
                business: business,
                tags: tags
            )
            if !success {
                errorMessage = String(
                    localized: "Failed to update person. Please try again.",
                    comment: "Error message for person update failure"
                )
            } else {
                editingPerson = nil
            }
        } else {
            // Add mode
            success = viewModel.createPerson(
                firstName: firstName,
                lastName: lastName,
                email: email,
                phone: phone,
                business: business,
                tags: tags
            ) != nil
            if !success {
                errorMessage = String(
                    localized: "Failed to create person. Please try again.",
                    comment: "Error message for person creation failure"
                )
            } else {
                showingAddPersonForm = false
            }
        }
        
        if !success {
            showingError = true
        }
    }
    
    private func deletePeople(at offsets: IndexSet) {
        let peopleToDelete = offsets.map { people[$0] }
        
        guard viewModel.deletePeople(peopleToDelete) else {
            errorMessage = String(
                localized: "Failed to delete person. Please try again.",
                comment: "Error message for person deletion failure"
            )
            showingError = true
            return
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Person.self, configurations: config)
    let context = ModelContext(container)
    let viewModel = PersonListViewModel(modelContext: context)
    
    return PeoplesView(viewModel: viewModel)
        .modelContainer(container)
}
