//
//  Task.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import Foundation
import SwiftData

@Model
final class Task {
    @Attribute(.unique) var id: UUID
    var title: String
    var taskDescription: String?
    var status: String // Stored as String for SwiftData compatibility
    var createdAt: Date
    var updatedAt: Date
    var completedAt: Date?
    
    @Relationship(deleteRule: .nullify, inverse: \Business.tasks)
    var business: Business?
    
    @Relationship(deleteRule: .nullify, inverse: \Person.tasks)
    var person: Person?
    
    init(
        id: UUID = UUID(),
        title: String,
        taskDescription: String? = nil,
        status: TaskStatus = .open,
        business: Business? = nil,
        person: Person? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        completedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.taskDescription = taskDescription
        self.status = status.rawValue
        self.business = business
        self.person = person
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.completedAt = completedAt
    }
    
    var taskStatus: TaskStatus {
        get {
            TaskStatus(rawValue: status) ?? .open
        }
        set {
            status = newValue.rawValue
            if newValue == .completed && completedAt == nil {
                completedAt = Date()
            } else if newValue == .open {
                completedAt = nil
            }
        }
    }
    
    var assignedEntityName: String? {
        if let person = person {
            return person.fullName
        } else if let business = business {
            return business.name
        }
        return nil
    }
    
    var assignedEntityType: String? {
        if person != nil {
            return String(localized: "Person", comment: "Entity type: Person")
        } else if business != nil {
            return String(localized: "Business", comment: "Entity type: Business")
        }
        return nil
    }
}

extension Task: Identifiable {}

