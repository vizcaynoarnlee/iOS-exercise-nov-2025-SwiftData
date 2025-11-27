//
//  BusinessRowView.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI

struct BusinessRowView: View {
    let business: Business
    let icon: String
    let iconColor: Color
    
    init(
        business: Business,
        icon: String = "building.fill",
        iconColor: Color = .orange
    ) {
        self.business = business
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
                Text(business.name)
                    .font(.body)
                    .foregroundColor(.primary)
                
                if let email = business.email, !email.isEmpty {
                    Text(email)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                if let categories = business.categories, !categories.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(categories) { category in
                                HStack(spacing: 4) {
                                    Text(category.name)
                                        .font(.caption2)
                                        .fontWeight(.medium)
                                }
                                .foregroundColor(.purple)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(Color.purple.opacity(0.1))
                                .cornerRadius(6)
                            }
                        }
                    }
                }
                
                if let tags = business.tags, !tags.isEmpty {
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

#Preview("Business with Categories and Tags") {
    let category1 = Category(name: "Technology")
    let category2 = Category(name: "Enterprise")
    let tag1 = Tag(name: "Client")
    let tag2 = Tag(name: "Priority")
    let business = Business(name: "Acme Corp", email: "contact@acmecorp.com")
    business.categories = [category1, category2]
    business.tags = [tag1, tag2]
    return BusinessRowView(business: business)
        .padding()
}

#Preview("Business with Categories Only") {
    let category1 = Category(name: "Retail")
    let category2 = Category(name: "Local")
    let business = Business(name: "Tech Solutions Inc", email: "info@techsolutions.com")
    business.categories = [category1, category2]
    return BusinessRowView(business: business)
        .padding()
}

#Preview("Business with Tags Only") {
    let tag1 = Tag(name: "VIP")
    let tag2 = Tag(name: "Follow-up")
    let tag3 = Tag(name: "Important")
    let business = Business(name: "Global Industries", email: "hello@globalindustries.com")
    business.tags = [tag1, tag2, tag3]
    return BusinessRowView(business: business)
        .padding()
}

#Preview("Business without Categories or Tags") {
    let business = Business(name: "New Business")
    return BusinessRowView(business: business)
        .padding()
}

