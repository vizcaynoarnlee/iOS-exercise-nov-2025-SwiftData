//
//  BusinessView.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI
import SwiftData

struct BusinessView: View {
    @Query(sort: \Business.name, order: .forward) private var businesses: [Business]
    let viewModel: BusinessListViewModel
    @State private var showingAddBusinessForm = false
    @State private var editingBusiness: Business?
    @State private var errorMessage: String?
    @State private var showingError = false
    
    var body: some View {
        Group {
            if businesses.isEmpty {
                EmptyStateView(
                    icon: "building",
                    title: String(localized: "No Businesses", comment: "Empty state title for businesses"),
                    message: String(localized: "Tap the + button to add a business", comment: "Empty state message for businesses")
                )
            } else {
                List {
                    ForEach(businesses) { business in
                        BusinessRowView(business: business)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                editingBusiness = business
                            }
                    }
                    .onDelete(perform: deleteBusinesses)
                }
            }
        }
        .sheet(item: $editingBusiness) { business in
            BusinessFormSheet(
                mode: .edit(business),
                onSave: { name, email, tags, categories in
                    handleBusinessSave(name, email, tags, categories, business: business)
                },
                onCancel: {
                    editingBusiness = nil
                }
            )
        }
        .sheet(isPresented: $showingAddBusinessForm) {
            BusinessFormSheet(
                mode: .add,
                onSave: { name, email, tags, categories in
                    handleBusinessSave(name, email, tags, categories, business: nil)
                },
                onCancel: {
                    showingAddBusinessForm = false
                }
            )
        }
        .errorAlert(errorMessage: $errorMessage, isPresented: $showingError)
    }
    
    private func handleBusinessSave(
        _ name: String,
        _ email: String?,
        _ tags: [Tag],
        _ categories: [Category],
        business: Business?
    ) {
        let success: Bool
        
        if let business = business {
            // Edit mode
            success = viewModel.updateBusiness(
                business,
                name: name,
                email: email,
                tags: tags,
                categories: categories
            )
            if !success {
                errorMessage = String(
                    localized: "Failed to update business. Please try again.",
                    comment: "Error message for business update failure"
                )
            } else {
                editingBusiness = nil
            }
        } else {
            // Add mode
            success = viewModel.createBusiness(
                name: name,
                email: email,
                tags: tags,
                categories: categories
            ) != nil
            if !success {
                errorMessage = String(
                    localized: "Failed to create business. Please try again.",
                    comment: "Error message for business creation failure"
                )
            } else {
                showingAddBusinessForm = false
            }
        }
        
        if !success {
            showingError = true
        }
    }
    
    private func deleteBusinesses(at offsets: IndexSet) {
        let businessesToDelete = offsets.map { businesses[$0] }
        
        guard viewModel.deleteBusinesses(businessesToDelete) else {
            errorMessage = String(
                localized: "Failed to delete business. Please try again.",
                comment: "Error message for business deletion failure"
            )
            showingError = true
            return
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Business.self, configurations: config)
    let context = ModelContext(container)
    let viewModel = BusinessListViewModel(modelContext: context)
    
    return BusinessView(viewModel: viewModel)
        .modelContainer(container)
}
