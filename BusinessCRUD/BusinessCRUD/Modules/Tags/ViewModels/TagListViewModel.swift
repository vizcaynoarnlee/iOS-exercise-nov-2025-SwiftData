//
//  TagListViewModel.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import Foundation
import SwiftData
import Observation

/// ViewModel for managing tags list and operations
@Observable
final class TagListViewModel {
    private var modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    /// Fetches all tags from the model context
    func fetchTags() -> [Tag] {
        let descriptor = FetchDescriptor<Tag>(
            sortBy: [SortDescriptor(\.name, order: .forward)]
        )
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            return []
        }
    }
    
    /// Creates a new tag
    /// - Parameter name: The name of the tag
    /// - Returns: The created tag or nil if creation failed
    func createTag(name: String) -> Tag? {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }
        
        let tag = Tag(name: name.trimmingCharacters(in: .whitespacesAndNewlines))
        modelContext.insert(tag)
        
        do {
            try modelContext.save()
            return tag
        } catch {
            modelContext.delete(tag)
            return nil
        }
    }
    
    /// Deletes a tag
    /// - Parameter tag: The tag to delete
    /// - Returns: True if deletion was successful, false otherwise
    func deleteTag(_ tag: Tag) -> Bool {
        modelContext.delete(tag)
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
    
    /// Updates an existing tag
    /// - Parameters:
    ///   - tag: The tag to update
    ///   - name: The new name for the tag
    /// - Returns: True if update was successful, false otherwise
    func updateTag(_ tag: Tag, name: String) -> Bool {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return false
        }
        
        tag.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        tag.updatedAt = Date()
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
    
    /// Deletes multiple tags
    /// - Parameter tags: The tags to delete
    /// - Returns: True if all deletions were successful, false otherwise
    func deleteTags(_ tags: [Tag]) -> Bool {
        for tag in tags {
            modelContext.delete(tag)
        }
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
}

