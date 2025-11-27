//
//  EmptyStateView.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI

/// Reusable empty state view component
struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    
    init(
        icon: String,
        title: String,
        message: String
    ) {
        self.icon = icon
        self.title = title
        self.message = message
    }
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            Text(title)
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

#Preview {
    EmptyStateView(
        icon: "tag",
        title: String(localized: "No Items", comment: "Preview empty state title"),
        message: String(localized: "Tap the + button to add an item", comment: "Preview empty state message")
    )
}

