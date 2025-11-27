//
//  PersonListViewModel.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import Foundation
import SwiftData
import Observation

/// ViewModel for managing people list and operations
@Observable
final class PersonListViewModel {
    private var modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    /// Fetches all people from the model context
    func fetchPeople() -> [Person] {
        let descriptor = FetchDescriptor<Person>(
            sortBy: [SortDescriptor(\.lastName, order: .forward)]
        )
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            return []
        }
    }
    
    /// Creates a new person
    /// - Parameters:
    ///   - firstName: The first name of the person
    ///   - lastName: The last name of the person
    ///   - email: The email of the person (optional)
    ///   - phone: The phone number of the person (optional)
    ///   - business: The business to assign to the person (optional)
    ///   - tags: The tags to assign to the person
    /// - Returns: The created person or nil if creation failed
    func createPerson(
        firstName: String,
        lastName: String,
        email: String?,
        phone: String?,
        business: Business?,
        tags: [Tag]
    ) -> Person? {
        guard !firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }
        
        let person = Person(
            firstName: firstName.trimmingCharacters(in: .whitespacesAndNewlines),
            lastName: lastName.trimmingCharacters(in: .whitespacesAndNewlines),
            email: email?.trimmingCharacters(in: .whitespacesAndNewlines),
            phone: phone?.trimmingCharacters(in: .whitespacesAndNewlines),
            business: business
        )
        
        if !tags.isEmpty {
            person.tags = tags
        }
        
        modelContext.insert(person)
        
        do {
            try modelContext.save()
            return person
        } catch {
            modelContext.delete(person)
            return nil
        }
    }
    
    /// Deletes a person
    /// - Parameter person: The person to delete
    /// - Returns: True if deletion was successful, false otherwise
    func deletePerson(_ person: Person) -> Bool {
        modelContext.delete(person)
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
    
    /// Updates an existing person
    /// - Parameters:
    ///   - person: The person to update
    ///   - firstName: The new first name for the person
    ///   - lastName: The new last name for the person
    ///   - email: The new email for the person (optional)
    ///   - phone: The new phone number for the person (optional)
    ///   - business: The business to assign to the person (optional)
    ///   - tags: The tags to assign to the person
    /// - Returns: True if update was successful, false otherwise
    func updatePerson(
        _ person: Person,
        firstName: String,
        lastName: String,
        email: String?,
        phone: String?,
        business: Business?,
        tags: [Tag]
    ) -> Bool {
        guard !firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !lastName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return false
        }
        
        person.firstName = firstName.trimmingCharacters(in: .whitespacesAndNewlines)
        person.lastName = lastName.trimmingCharacters(in: .whitespacesAndNewlines)
        person.email = email?.trimmingCharacters(in: .whitespacesAndNewlines)
        person.phone = phone?.trimmingCharacters(in: .whitespacesAndNewlines)
        person.business = business
        person.updatedAt = Date()
        
        person.tags = tags.isEmpty ? nil : tags
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
    
    /// Deletes multiple people
    /// - Parameter people: The people to delete
    /// - Returns: True if all deletions were successful, false otherwise
    func deletePeople(_ people: [Person]) -> Bool {
        for person in people {
            modelContext.delete(person)
        }
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
}

