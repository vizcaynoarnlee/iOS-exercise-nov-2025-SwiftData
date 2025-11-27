//
//  ContactsView.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI
import SwiftData

struct ContactsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var selectedContactType: ContactType = .people
    @State private var showingAddOptions = false
    @State private var showingBusinessForm = false
    @State private var showingPersonForm = false
    @State private var businessViewModel: BusinessListViewModel?
    @State private var personViewModel: PersonListViewModel?
    @State private var errorMessage: String?
    @State private var showingError = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                segmentedControl
                
                Group {
                    switch selectedContactType {
                    case .people:
                        if let personViewModel = personViewModel {
                            PeoplesView(viewModel: personViewModel)
                        }
                    case .business:
                        if let businessViewModel = businessViewModel {
                            BusinessView(viewModel: businessViewModel)
                        }
                    }
                }
            }
            .navigationTitle(String(localized: "Contacts", comment: "Contacts view title"))
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddOptions = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .confirmationDialog(
                String(localized: "Add Contact", comment: "Add contact dialog title"),
                isPresented: $showingAddOptions,
                titleVisibility: .visible
            ) {
                Button(String(localized: "People", comment: "Add people option")) {
                    selectedContactType = .people
                    showingPersonForm = true
                }
                
                Button(String(localized: "Business", comment: "Add business option")) {
                    selectedContactType = .business
                    showingBusinessForm = true
                }
                
                Button(String(localized: "Cancel", comment: "Cancel button"), role: .cancel) {
                    showingAddOptions = false
                }
            }
            .sheet(isPresented: $showingBusinessForm) {
                BusinessFormSheet(
                    mode: .add,
                    onSave: { name, email, tags, categories in
                        handleBusinessSave(name: name, email: email, tags: tags, categories: categories)
                    },
                    onCancel: {
                        showingBusinessForm = false
                    }
                )
            }
            .sheet(isPresented: $showingPersonForm) {
                PersonFormSheet(
                    mode: .add,
                    onSave: { firstName, lastName, email, phone, business, tags in
                        handlePersonSave(
                            firstName: firstName,
                            lastName: lastName,
                            email: email,
                            phone: phone,
                            business: business,
                            tags: tags
                        )
                    },
                    onCancel: {
                        showingPersonForm = false
                    }
                )
            }
            .errorAlert(errorMessage: $errorMessage, isPresented: $showingError)
            .onAppear {
                if businessViewModel == nil {
                    businessViewModel = BusinessListViewModel(modelContext: modelContext)
                }
                if personViewModel == nil {
                    personViewModel = PersonListViewModel(modelContext: modelContext)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }
    
    private func handleBusinessSave(name: String, email: String?, tags: [Tag], categories: [Category]) {
        guard let businessViewModel = businessViewModel else {
            return
        }
        
        guard businessViewModel.createBusiness(
            name: name,
            email: email,
            tags: tags,
            categories: categories
        ) != nil else {
            errorMessage = String(
                localized: "Failed to create business. Please try again.",
                comment: "Error message for business creation failure"
            )
            showingError = true
            return
        }
        
        showingBusinessForm = false
    }
    
    private func handlePersonSave(
        firstName: String,
        lastName: String,
        email: String?,
        phone: String?,
        business: Business?,
        tags: [Tag]
    ) {
        guard let personViewModel = personViewModel else {
            return
        }
        
        guard personViewModel.createPerson(
            firstName: firstName,
            lastName: lastName,
            email: email,
            phone: phone,
            business: business,
            tags: tags
        ) != nil else {
            errorMessage = String(
                localized: "Failed to create person. Please try again.",
                comment: "Error message for person creation failure"
            )
            showingError = true
            return
        }
        
        showingPersonForm = false
    }
    
    private var segmentedControl: some View {
        Picker("Contact Type", selection: $selectedContactType) {
            ForEach(ContactType.allCases, id: \.self) { type in
                Text(type.displayName).tag(type)
            }
        }
        .pickerStyle(.segmented)
        .padding()
    }
}

#Preview {
    ContactsView()
        .modelContainer(for: [Person.self, Business.self], inMemory: true)
}
