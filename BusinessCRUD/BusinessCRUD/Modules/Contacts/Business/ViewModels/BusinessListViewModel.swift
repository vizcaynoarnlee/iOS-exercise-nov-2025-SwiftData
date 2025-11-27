//
//  BusinessListViewModel.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import Foundation
import SwiftData
import Observation

/// ViewModel for managing businesses list and operations
@Observable
final class BusinessListViewModel {
    private var modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    /// Fetches all businesses from the model context
    func fetchBusinesses() -> [Business] {
        let descriptor = FetchDescriptor<Business>(
            sortBy: [SortDescriptor(\.name, order: .forward)]
        )
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            return []
        }
    }
    
    /// Creates a new business
    /// - Parameters:
    ///   - name: The name of the business
    ///   - email: The email of the business (optional)
    ///   - tags: The tags to assign to the business
    ///   - categories: The categories to assign to the business
    /// - Returns: The created business or nil if creation failed
    func createBusiness(
        name: String,
        email: String?,
        tags: [Tag],
        categories: [Category]
    ) -> Business? {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }
        
        let business = Business(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            email: email?.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        
        if !tags.isEmpty {
            business.tags = tags
        }
        
        if !categories.isEmpty {
            business.categories = categories
        }
        
        modelContext.insert(business)
        
        do {
            try modelContext.save()
            return business
        } catch {
            modelContext.delete(business)
            return nil
        }
    }
    
    /// Deletes a business
    /// - Parameter business: The business to delete
    /// - Returns: True if deletion was successful, false otherwise
    func deleteBusiness(_ business: Business) -> Bool {
        modelContext.delete(business)
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
    
    /// Updates an existing business
    /// - Parameters:
    ///   - business: The business to update
    ///   - name: The new name for the business
    ///   - email: The new email for the business (optional)
    ///   - tags: The tags to assign to the business
    ///   - categories: The categories to assign to the business
    /// - Returns: True if update was successful, false otherwise
    func updateBusiness(
        _ business: Business,
        name: String,
        email: String?,
        tags: [Tag],
        categories: [Category]
    ) -> Bool {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return false
        }
        
        business.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        business.email = email?.trimmingCharacters(in: .whitespacesAndNewlines)
        business.updatedAt = Date()
        
        business.tags = tags.isEmpty ? nil : tags
        business.categories = categories.isEmpty ? nil : categories
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
    
    /// Deletes multiple businesses
    /// - Parameter businesses: The businesses to delete
    /// - Returns: True if all deletions were successful, false otherwise
    func deleteBusinesses(_ businesses: [Business]) -> Bool {
        for business in businesses {
            modelContext.delete(business)
        }
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
}

