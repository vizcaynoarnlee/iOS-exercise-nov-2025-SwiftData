//
//  CategorySelectionView.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI
import SwiftData

struct CategorySelectionView: View {
    @Query(sort: \Category.name, order: .forward) private var allCategories: [Category]
    @Binding var selectedCategories: Set<UUID>
    
    var body: some View {
        List {
            ForEach(allCategories) { category in
                Button {
                    if selectedCategories.contains(category.id) {
                        selectedCategories.remove(category.id)
                    } else {
                        selectedCategories.insert(category.id)
                    }
                } label: {
                    HStack {
                        Text(category.name)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        if selectedCategories.contains(category.id) {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
        }
        .navigationTitle(String(localized: "Select Categories", comment: "Category selection view title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        CategorySelectionView(selectedCategories: .constant(Set<UUID>()))
            .modelContainer(for: Category.self, inMemory: true)
    }
}

