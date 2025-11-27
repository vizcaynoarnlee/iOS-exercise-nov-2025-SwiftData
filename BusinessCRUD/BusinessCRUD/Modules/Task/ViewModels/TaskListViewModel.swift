//
//  TaskListViewModel.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import Foundation
import SwiftData
import Observation

/// ViewModel for managing tasks list and operations
@Observable
final class TaskListViewModel {
    private var modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    /// Fetches all tasks from the model context
    func fetchTasks() -> [Task] {
        let descriptor = FetchDescriptor<Task>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            return []
        }
    }
    
    /// Creates a new task
    /// - Parameters:
    ///   - title: The title of the task
    ///   - taskDescription: The description of the task (optional)
    ///   - status: The status of the task
    ///   - business: The business to assign to the task (optional, mutually exclusive with person)
    ///   - person: The person to assign to the task (optional, mutually exclusive with business)
    /// - Returns: The created task or nil if creation failed
    func createTask(
        title: String,
        taskDescription: String?,
        status: TaskStatus,
        business: Business?,
        person: Person?
    ) -> Task? {
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return nil
        }
        
        let task = Task(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            taskDescription: taskDescription?.trimmingCharacters(in: .whitespacesAndNewlines),
            status: status,
            business: business,
            person: person
        )
        
        modelContext.insert(task)
        
        do {
            try modelContext.save()
            return task
        } catch {
            modelContext.delete(task)
            return nil
        }
    }
    
    /// Deletes a task
    /// - Parameter task: The task to delete
    /// - Returns: True if deletion was successful, false otherwise
    func deleteTask(_ task: Task) -> Bool {
        modelContext.delete(task)
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
    
    /// Updates an existing task
    /// - Parameters:
    ///   - task: The task to update
    ///   - title: The new title for the task
    ///   - taskDescription: The new description for the task (optional)
    ///   - status: The new status for the task
    ///   - business: The business to assign to the task (optional, mutually exclusive with person)
    ///   - person: The person to assign to the task (optional, mutually exclusive with business)
    /// - Returns: True if update was successful, false otherwise
    func updateTask(
        _ task: Task,
        title: String,
        taskDescription: String?,
        status: TaskStatus,
        business: Business?,
        person: Person?
    ) -> Bool {
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return false
        }
        
        task.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        task.taskDescription = taskDescription?.trimmingCharacters(in: .whitespacesAndNewlines)
        task.taskStatus = status
        task.business = business
        task.person = person
        task.updatedAt = Date()
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
    
    /// Deletes multiple tasks
    /// - Parameter tasks: The tasks to delete
    /// - Returns: True if all deletions were successful, false otherwise
    func deleteTasks(_ tasks: [Task]) -> Bool {
        for task in tasks {
            modelContext.delete(task)
        }
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
    
    /// Completes a task
    /// - Parameter task: The task to complete
    /// - Returns: True if completion was successful, false otherwise
    func completeTask(_ task: Task) -> Bool {
        task.taskStatus = .completed
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
    
    /// Reopens a task
    /// - Parameter task: The task to reopen
    /// - Returns: True if reopening was successful, false otherwise
    func reopenTask(_ task: Task) -> Bool {
        task.taskStatus = .open
        
        do {
            try modelContext.save()
            return true
        } catch {
            return false
        }
    }
}

