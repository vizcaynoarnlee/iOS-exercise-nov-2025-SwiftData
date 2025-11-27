//
//  Business.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import Foundation
import SwiftData

@Model
final class Business {
    @Attribute(.unique) var id: UUID
    var name: String
    var email: String?
    var createdAt: Date
    var updatedAt: Date
    
    @Relationship(deleteRule: .nullify, inverse: \Category.businesses)
    var categories: [Category]?
    
    @Relationship(deleteRule: .nullify, inverse: \Tag.businesses)
    var tags: [Tag]?
    
    @Relationship(deleteRule: .nullify)
    var people: [Person]?
    
    @Relationship(deleteRule: .nullify)
    var tasks: [Task]?
    
    init(
        id: UUID = UUID(),
        name: String,
        email: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.email = email
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

extension Business: Identifiable {}

