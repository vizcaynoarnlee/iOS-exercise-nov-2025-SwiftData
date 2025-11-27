//
//  TaskView.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI
import SwiftData

struct TaskView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Category.name) private var categories: [Category]
    @Query(sort: \Tag.name) private var tags: [Tag]
    
    @State private var selectedTaskFilter: TaskFilterType = .open
    @State private var selectedCategory: Category?
    @State private var selectedTag: Tag?
    @State private var showingAddOptions = false
    @State private var showingTaskForm = false
    @State private var taskFormMode: TaskMode = .addPersonTask
    @State private var taskViewModel: TaskListViewModel?
    @State private var errorMessage: String?
    @State private var showingError = false
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                segmentedControl
                filterSection
                
                Group {
                    switch selectedTaskFilter {
                    case .open:
                        if let taskViewModel = taskViewModel {
                            OpenTasksView(
                                viewModel: taskViewModel,
                                selectedCategory: selectedCategory,
                                selectedTag: selectedTag
                            )
                        }
                    case .completed:
                        if let taskViewModel = taskViewModel {
                            CompletedTasksView(
                                viewModel: taskViewModel,
                                selectedCategory: selectedCategory,
                                selectedTag: selectedTag
                            )
                        }
                    }
                }
            }
            .navigationTitle(String(localized: "Tasks", comment: "Tasks view title"))
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddOptions = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .confirmationDialog(
                String(localized: "Add Task", comment: "Add task dialog title"),
                isPresented: $showingAddOptions,
                titleVisibility: .visible
            ) {
                Button(String(localized: "Person Task", comment: "Add person task option")) {
                    taskFormMode = .addPersonTask
                    showingTaskForm = true
                }
                
                Button(String(localized: "Business Task", comment: "Add business task option")) {
                    taskFormMode = .addBusinessTask
                    showingTaskForm = true
                }
                
                Button(String(localized: "Cancel", comment: "Cancel button"), role: .cancel) {
                    showingAddOptions = false
                }
            }
            .sheet(isPresented: $showingTaskForm) {
                TaskFormSheet(
                    mode: taskFormMode,
                    onSave: { title, description, status, business, person in
                        handleTaskSave(
                            title: title,
                            description: description,
                            status: status,
                            business: business,
                            person: person
                        )
                    },
                    onCancel: {
                        showingTaskForm = false
                    }
                )
            }
            .errorAlert(errorMessage: $errorMessage, isPresented: $showingError)
            .onAppear {
                if taskViewModel == nil {
                    taskViewModel = TaskListViewModel(modelContext: modelContext)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }
    
    private func handleTaskSave(
        title: String,
        description: String?,
        status: TaskStatus,
        business: Business?,
        person: Person?
    ) {
        guard let taskViewModel = taskViewModel else {
            return
        }
        
        guard taskViewModel.createTask(
            title: title,
            taskDescription: description,
            status: status,
            business: business,
            person: person
        ) != nil else {
            errorMessage = String(
                localized: "Failed to create task. Please try again.",
                comment: "Error message for task creation failure"
            )
            showingError = true
            return
        }
        
        showingTaskForm = false
    }
    
    private var segmentedControl: some View {
        Picker("Task Filter", selection: $selectedTaskFilter) {
            ForEach(TaskFilterType.allCases, id: \.self) { filter in
                Text(filter.displayName).tag(filter)
            }
        }
        .pickerStyle(.segmented)
        .padding()
    }
    
    private var filterSection: some View {
        HStack(spacing: 16) {
            categoryFilter
            tagFilter
            if selectedCategory != nil || selectedTag != nil {
                clearFiltersButton
            }
            Spacer()
        }
        .padding(.horizontal)
        .padding(.bottom, 8)
    }
    
    private var categoryFilter: some View {
        Menu {
            Button(String(localized: "All Categories", comment: "All categories filter option")) {
                selectedCategory = nil
            }
            
            Divider()
            
            ForEach(categories) { category in
                Button(category.name) {
                    selectedCategory = category
                }
            }
        } label: {
            HStack {
                Image(systemName: "folder")
                Text(selectedCategory?.name ?? String(localized: "Category", comment: "Category filter label"))
                    .lineLimit(1)
                Image(systemName: "chevron.down")
                    .font(.caption)
            }
            .font(.subheadline)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.systemGray6))
            .cornerRadius(8)
        }
    }
    
    private var tagFilter: some View {
        Menu {
            Button(String(localized: "All Tags", comment: "All tags filter option")) {
                selectedTag = nil
            }
            
            Divider()
            
            ForEach(tags) { tag in
                Button(tag.name) {
                    selectedTag = tag
                }
            }
        } label: {
            HStack {
                Image(systemName: "tag")
                Text(selectedTag?.name ?? String(localized: "Tag", comment: "Tag filter label"))
                    .lineLimit(1)
                Image(systemName: "chevron.down")
                    .font(.caption)
            }
            .font(.subheadline)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(.systemGray6))
            .cornerRadius(8)
        }
    }
    
    private var clearFiltersButton: some View {
        Button {
            selectedCategory = nil
            selectedTag = nil
        } label: {
            Image(systemName: "xmark.circle.fill")
                .foregroundColor(.secondary)
        }
    }
}

#Preview {
    TaskView()
        .modelContainer(
            for: [Task.self, Category.self, Tag.self, Business.self, Person.self],
            inMemory: true
        )
}
