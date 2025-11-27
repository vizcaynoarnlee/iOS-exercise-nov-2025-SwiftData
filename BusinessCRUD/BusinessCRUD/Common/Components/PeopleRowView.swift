//
//  PeopleRowView.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI

struct PeopleRowView: View {
    let person: Person
    let icon: String
    let iconColor: Color
    
    init(
        person: Person,
        icon: String = "person.fill",
        iconColor: Color = .green
    ) {
        self.person = person
        self.icon = icon
        self.iconColor = iconColor
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(iconColor)
                .font(.title3)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(person.fullName)
                    .font(.body)
                    .foregroundColor(.primary)
                
                if let email = person.email, !email.isEmpty {
                    Text(email)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                if let business = person.business {
                    HStack(spacing: 4) {
                        Image(systemName: "building.fill")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(business.name)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                if let tags = person.tags, !tags.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(tags) { tag in
                                Text(tag.name)
                                    .font(.caption2)
                                    .fontWeight(.medium)
                                    .foregroundColor(.blue)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 3)
                                    .background(Color.blue.opacity(0.1))
                                    .cornerRadius(6)
                            }
                        }
                    }
                }
            }
        }
        .contentShape(Rectangle())
    }
}

#Preview("Person with Business and Tags") {
    let tag1 = Tag(name: "Important")
    let tag2 = Tag(name: "Client")
    let business = Business(name: "Acme Corp")
    let person = Person(firstName: "John", lastName: "Doe", email: "john.doe@example.com")
    person.business = business
    person.tags = [tag1, tag2]
    return PeopleRowView(person: person)
        .padding()
}

#Preview("Person with Business Only") {
    let business = Business(name: "Tech Solutions Inc")
    let person = Person(firstName: "Jane", lastName: "Smith", email: "jane.smith@example.com")
    person.business = business
    return PeopleRowView(person: person)
        .padding()
}

#Preview("Person with Tags Only") {
    let tag1 = Tag(name: "VIP")
    let tag2 = Tag(name: "Priority")
    let tag3 = Tag(name: "Follow-up")
    let person = Person(firstName: "Bob", lastName: "Johnson", email: "bob.johnson@example.com")
    person.tags = [tag1, tag2, tag3]
    return PeopleRowView(person: person)
        .padding()
}

#Preview("Person without Business or Tags") {
    let person = Person(firstName: "Alice", lastName: "Williams")
    return PeopleRowView(person: person)
        .padding()
}

