//
//  TagSelectionView.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI
import SwiftData

struct TagSelectionView: View {
    @Query(sort: \Tag.name, order: .forward) private var allTags: [Tag]
    @Binding var selectedTags: Set<UUID>
    
    var body: some View {
        List {
            ForEach(allTags) { tag in
                Button {
                    if selectedTags.contains(tag.id) {
                        selectedTags.remove(tag.id)
                    } else {
                        selectedTags.insert(tag.id)
                    }
                } label: {
                    HStack {
                        Text(tag.name)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        if selectedTags.contains(tag.id) {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
        }
        .navigationTitle(String(localized: "Select Tags", comment: "Tag selection view title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        TagSelectionView(selectedTags: .constant(Set<UUID>()))
            .modelContainer(for: Tag.self, inMemory: true)
    }
}

