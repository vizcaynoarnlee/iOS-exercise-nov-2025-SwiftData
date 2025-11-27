//
//  EntityRowView.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI

/// Reusable row view for displaying entities with an icon and name
struct EntityRowView: View {
    let icon: String
    let iconColor: Color
    let title: String
    
    init(
        icon: String = "tag.fill",
        iconColor: Color = .blue,
        title: String
    ) {
        self.icon = icon
        self.iconColor = iconColor
        self.title = title
    }
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(iconColor)
                .frame(width: 24)
            
            Text(title)
                .font(.body)
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    List {
        EntityRowView(title: "Sample Item")
        EntityRowView(icon: "person.fill", iconColor: .green, title: "Person")
        EntityRowView(icon: "building.fill", iconColor: .orange, title: "Business")
    }
}

