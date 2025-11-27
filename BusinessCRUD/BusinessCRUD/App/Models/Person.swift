//
//  Person.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import Foundation
import SwiftData

@Model
final class Person {
    @Attribute(.unique) var id: UUID
    var firstName: String
    var lastName: String
    var email: String?
    var phone: String?
    var createdAt: Date
    var updatedAt: Date
    
    @Relationship(deleteRule: .nullify, inverse: \Business.people)
    var business: Business?
    
    @Relationship(deleteRule: .nullify, inverse: \Tag.people)
    var tags: [Tag]?
    
    @Relationship(deleteRule: .nullify)
    var tasks: [Task]?
    
    init(
        id: UUID = UUID(),
        firstName: String,
        lastName: String,
        email: String? = nil,
        phone: String? = nil,
        business: Business? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.firstName = firstName
        self.lastName = lastName
        self.email = email
        self.phone = phone
        self.business = business
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    var fullName: String {
        "\(firstName) \(lastName)"
    }
}

extension Person: Identifiable {}

