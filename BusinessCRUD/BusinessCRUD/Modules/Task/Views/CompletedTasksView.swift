//
//  CompletedTasksView.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI
import SwiftData

struct CompletedTasksView: View {
    @Query(
        filter: #Predicate<Task> { task in
            task.status == "completed"
        },
        sort: \Task.completedAt,
        order: .reverse
    ) private var allCompletedTasks: [Task]
    
    let viewModel: TaskListViewModel
    let selectedCategory: Category?
    let selectedTag: Tag?
    
    @State private var showingTaskForm = false
    @State private var editingTask: Task?
    @State private var errorMessage: String?
    @State private var showingError = false
    
    private var completedTasks: [Task] {
        var filtered = allCompletedTasks
        
        if let selectedCategory = selectedCategory {
            filtered = filtered.filter { task in
                if let business = task.business,
                   let categories = business.categories {
                    return categories.contains(selectedCategory)
                }
                return false
            }
        }
        
        if let selectedTag = selectedTag {
            filtered = filtered.filter { task in
                if let business = task.business,
                   let tags = business.tags {
                    return tags.contains(selectedTag)
                } else if let person = task.person,
                          let tags = person.tags {
                    return tags.contains(selectedTag)
                }
                return false
            }
        }
        
        return filtered
    }
    
    private var taskFormMode: TaskMode? {
        guard let task = editingTask else {
            return nil
        }
        
        if task.person != nil {
            return .editPersonTask(task)
        } else if task.business != nil {
            return .editBusinessTask(task)
        }
        return nil
    }
    
    var body: some View {
        Group {
            if completedTasks.isEmpty {
                EmptyStateView(
                    icon: "checkmark.circle",
                    title: String(localized: "No Completed Tasks", comment: "Empty state title for completed tasks"),
                    message: String(localized: "Complete tasks to see them here", comment: "Empty state message for completed tasks")
                )
            } else {
                List {
                    ForEach(completedTasks) { task in
                        TaskRowView(
                            task: task,
                            icon: "checkmark.circle.fill",
                            iconColor: .green,
                            onToggleStatus: {
                                toggleTaskStatus(task)
                            }
                        )
                        .contentShape(Rectangle())
                        .onTapGesture {
                            editingTask = task
                        }
                    }
                    .onDelete(perform: deleteTasks)
                }
            }
        }
        .sheet(item: $editingTask) { task in
            let mode: TaskMode? = {
                if task.person != nil {
                    return .editPersonTask(task)
                } else if task.business != nil {
                    return .editBusinessTask(task)
                }
                return nil
            }()
            
            if let mode = mode {
                TaskFormSheet(
                    mode: mode,
                    onSave: { title, description, status, business, person in
                        handleTaskSave(
                            title,
                            description,
                            status,
                            business,
                            person,
                            task: task
                        )
                    },
                    onCancel: {
                        editingTask = nil
                    }
                )
            }
        }
        .errorAlert(errorMessage: $errorMessage, isPresented: $showingError)
    }
    
    private func handleTaskSave(
        _ title: String,
        _ description: String?,
        _ status: TaskStatus,
        _ business: Business?,
        _ person: Person?,
        task: Task
    ) {
        guard viewModel.updateTask(
            task,
            title: title,
            taskDescription: description,
            status: status,
            business: business,
            person: person
        ) else {
            errorMessage = String(
                localized: "Failed to update task. Please try again.",
                comment: "Error message for task update failure"
            )
            showingError = true
            return
        }
        
        editingTask = nil
    }
    
    private func toggleTaskStatus(_ task: Task) {
        if task.taskStatus == .open {
            guard viewModel.completeTask(task) else {
                errorMessage = String(
                    localized: "Failed to complete task. Please try again.",
                    comment: "Error message for task completion failure"
                )
                showingError = true
                return
            }
        } else {
            guard viewModel.reopenTask(task) else {
                errorMessage = String(
                    localized: "Failed to reopen task. Please try again.",
                    comment: "Error message for task reopen failure"
                )
                showingError = true
                return
            }
        }
    }
    
    private func deleteTasks(at offsets: IndexSet) {
        let tasksToDelete = offsets.map { completedTasks[$0] }
        
        guard viewModel.deleteTasks(tasksToDelete) else {
            errorMessage = String(
                localized: "Failed to delete task. Please try again.",
                comment: "Error message for task deletion failure"
            )
            showingError = true
            return
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Task.self, configurations: config)
    let context = ModelContext(container)
    let viewModel = TaskListViewModel(modelContext: context)
    
    return CompletedTasksView(
        viewModel: viewModel,
        selectedCategory: nil,
        selectedTag: nil
    )
    .modelContainer(container)
}

