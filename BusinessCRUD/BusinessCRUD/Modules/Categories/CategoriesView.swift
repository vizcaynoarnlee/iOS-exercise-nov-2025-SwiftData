//
//  CategoriesView.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI
import SwiftData

struct CategoriesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Category.name, order: .forward) private var categories: [Category]
    @State private var viewModel: CategoryListViewModel?
    @State private var showingAddCategoryForm = false
    @State private var editingCategory: Category?
    @State private var errorMessage: String?
    @State private var showingError = false
    
    var body: some View {
        NavigationStack {
            Group {
                if categories.isEmpty {
                    emptyStateView
                } else {
                    categoriesListView
                }
            }
            .navigationTitle(String(localized: "Categories", comment: "Categories view title"))
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddCategoryForm = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(item: $editingCategory) { category in
                CategoryFormSheet(
                    mode: .edit(category),
                    onSave: { name in
                        handleCategorySave(name, category: category)
                    },
                    onCancel: {
                        editingCategory = nil
                    }
                )
            }
            .sheet(isPresented: $showingAddCategoryForm) {
                CategoryFormSheet(
                    mode: .add,
                    onSave: { name in
                        handleCategorySave(name, category: nil)
                    },
                    onCancel: {
                        showingAddCategoryForm = false
                    }
                )
            }
            .errorAlert(errorMessage: $errorMessage, isPresented: $showingError)
            .onAppear {
                if viewModel == nil {
                    viewModel = CategoryListViewModel(modelContext: modelContext)
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        EmptyStateView(
            icon: "tag",
            title: String(localized: "No Categories", comment: "Empty state title"),
            message: String(localized: "Tap the + button to add a category", comment: "Empty state message")
        )
    }
    
    private var categoriesListView: some View {
        List {
            ForEach(categories) { category in
                EntityRowView(
                    icon: "folder.fill",
                    iconColor: .purple,
                    title: category.name
                )
                .contentShape(Rectangle())
                .onTapGesture {
                    editingCategory = category
                }
            }
            .onDelete(perform: deleteCategories)
        }
    }
    
    private func handleCategorySave(_ categoryName: String, category: Category?) {
        guard let viewModel = viewModel else {
            return
        }
        
        let success: Bool
        
        if let category = category {
            // Edit mode
            success = viewModel.updateCategory(category, name: categoryName)
            if !success {
                errorMessage = String(
                    localized: "Failed to update category. Please try again.",
                    comment: "Error message for category update failure"
                )
            } else {
                editingCategory = nil
            }
        } else {
            // Add mode
            success = viewModel.createCategory(name: categoryName) != nil
            if !success {
                errorMessage = String(
                    localized: "Failed to create category. Please try again.",
                    comment: "Error message for category creation failure"
                )
            } else {
                showingAddCategoryForm = false
            }
        }
        
        if !success {
            showingError = true
        }
    }
    
    private func deleteCategories(at offsets: IndexSet) {
        guard let viewModel = viewModel else {
            return
        }
        
        let categoriesToDelete = offsets.map { categories[$0] }
        
        guard viewModel.deleteCategories(categoriesToDelete) else {
            errorMessage = String(
                localized: "Failed to delete category. Please try again.",
                comment: "Error message for category deletion failure"
            )
            showingError = true
            return
        }
    }
}


#Preview {
    CategoriesView()
        .modelContainer(for: Category.self, inMemory: true)
}
