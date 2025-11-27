//
//  CategoryListViewModel.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import Foundation
import SwiftData
import Observation

/// ViewModel for managing categories list and operations
@Observable
final class CategoryListViewModel {
    private var modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    /// Fetches all categories from the model context
    func fetchCategories() -> [Category] {
        let descriptor = FetchDescriptor<Category>(
            sortBy: [SortDescriptor(\.name, order: .forward)]
        )
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            return []
        }
    }
    
    /// Creates a new category
    /// - Parameter name: The name of the category
    /// - Returns: The created category or nil if creation failed
    func createCategory(name: String) -> Category? {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }
        
        let category = Category(name: name.trimmingCharacters(in: .whitespacesAndNewlines))
        modelContext.insert(category)
        
        do {
            try modelContext.save()
            return category
        } catch {
            modelContext.delete(category)
            return nil
        }
    }
    
    /// Deletes a category
    /// - Parameter category: The category to delete
    /// - Returns: True if deletion was successful, false otherwise
    func deleteCategory(_ category: Category) -> Bool {
        modelContext.delete(category)
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
    
    /// Updates an existing category
    /// - Parameters:
    ///   - category: The category to update
    ///   - name: The new name for the category
    /// - Returns: True if update was successful, false otherwise
    func updateCategory(_ category: Category, name: String) -> Bool {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return false
        }
        
        category.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        category.updatedAt = Date()
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
    
    /// Deletes multiple categories
    /// - Parameter categories: The categories to delete
    /// - Returns: True if all deletions were successful, false otherwise
    func deleteCategories(_ categories: [Category]) -> Bool {
        for category in categories {
            modelContext.delete(category)
        }
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
}

