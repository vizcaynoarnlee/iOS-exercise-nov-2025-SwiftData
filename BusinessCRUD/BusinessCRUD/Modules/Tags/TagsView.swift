//
//  TagsView.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI
import SwiftData

struct TagsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Tag.name, order: .forward) private var tags: [Tag]
    @State private var viewModel: TagListViewModel?
    @State private var showingAddTagForm = false
    @State private var editingTag: Tag?
    @State private var errorMessage: String?
    @State private var showingError = false
    
    var body: some View {
        NavigationStack {
            Group {
                if tags.isEmpty {
                    emptyStateView
                } else {
                    tagsListView
                }
            }
            .navigationTitle(String(localized: "Tags", comment: "Tags view title"))
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddTagForm = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(item: $editingTag) { tag in
                TagFormSheet(
                    mode: .edit(tag),
                    onSave: { name in
                        handleTagSave(name, tag: tag)
                    },
                    onCancel: {
                        editingTag = nil
                    }
                )
            }
            .sheet(isPresented: $showingAddTagForm) {
                TagFormSheet(
                    mode: .add,
                    onSave: { name in
                        handleTagSave(name, tag: nil)
                    },
                    onCancel: {
                        showingAddTagForm = false
                    }
                )
            }
            .errorAlert(errorMessage: $errorMessage, isPresented: $showingError)
            .onAppear {
                if viewModel == nil {
                    viewModel = TagListViewModel(modelContext: modelContext)
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        EmptyStateView(
            icon: "tag",
            title: String(localized: "No Tags", comment: "Empty state title"),
            message: String(localized: "Tap the + button to add a tag", comment: "Empty state message")
        )
    }
    
    private var tagsListView: some View {
        List {
            ForEach(tags) { tag in
                EntityRowView(
                    icon: "tag.fill",
                    iconColor: .blue,
                    title: tag.name
                )
                .contentShape(Rectangle())
                .onTapGesture {
                    editingTag = tag
                }
            }
            .onDelete(perform: deleteTags)
        }
    }
    
    private func handleTagSave(_ tagName: String, tag: Tag?) {
        guard let viewModel = viewModel else {
            return
        }
        
        let success: Bool
        
        if let tag = tag {
            // Edit mode
            success = viewModel.updateTag(tag, name: tagName)
            if !success {
                errorMessage = String(
                    localized: "Failed to update tag. Please try again.",
                    comment: "Error message for tag update failure"
                )
            } else {
                editingTag = nil
            }
        } else {
            // Add mode
            success = viewModel.createTag(name: tagName) != nil
            if !success {
                errorMessage = String(
                    localized: "Failed to create tag. Please try again.",
                    comment: "Error message for tag creation failure"
                )
            } else {
                showingAddTagForm = false
            }
        }
        
        if !success {
            showingError = true
        }
    }
    
    private func deleteTags(at offsets: IndexSet) {
        guard let viewModel = viewModel else {
            return
        }
        
        let tagsToDelete = offsets.map { tags[$0] }
        
        guard viewModel.deleteTags(tagsToDelete) else {
            errorMessage = String(
                localized: "Failed to delete tag. Please try again.",
                comment: "Error message for tag deletion failure"
            )
            showingError = true
            return
        }
    }
}


#Preview {
    TagsView()
        .modelContainer(for: Tag.self, inMemory: true)
}
