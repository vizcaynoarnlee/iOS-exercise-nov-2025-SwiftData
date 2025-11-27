//
//  TaskFormSheet.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI
import SwiftData

/// Reusable form sheet for adding or editing a task
struct TaskFormSheet: View {
    let mode: TaskMode
    let onSave: (String, String?, TaskStatus, Business?, Person?) -> Void
    let onCancel: () -> Void
    
    @Query(sort: \Business.name, order: .forward) private var allBusinesses: [Business]
    @Query(sort: \Person.lastName, order: .forward) private var allPeople: [Person]
    
    @State private var taskTitle: String
    @State private var taskDescription: String
    @State private var taskStatus: TaskStatus
    @State private var selectedBusinessId: UUID?
    @State private var selectedPersonId: UUID?
    @FocusState private var focusedField: Field?
    
    enum Field {
        case title
        case description
    }
    
    init(
        mode: TaskMode,
        onSave: @escaping (String, String?, TaskStatus, Business?, Person?) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.mode = mode
        self.onSave = onSave
        self.onCancel = onCancel
        
        switch mode {
        case .addPersonTask:
            _taskTitle = State(initialValue: "")
            _taskDescription = State(initialValue: "")
            _taskStatus = State(initialValue: .open)
            _selectedBusinessId = State(initialValue: nil)
            _selectedPersonId = State(initialValue: nil)
        case .addBusinessTask:
            _taskTitle = State(initialValue: "")
            _taskDescription = State(initialValue: "")
            _taskStatus = State(initialValue: .open)
            _selectedBusinessId = State(initialValue: nil)
            _selectedPersonId = State(initialValue: nil)
        case .editPersonTask(let task):
            _taskTitle = State(initialValue: task.title)
            _taskDescription = State(initialValue: task.taskDescription ?? "")
            _taskStatus = State(initialValue: task.taskStatus)
            _selectedBusinessId = State(initialValue: nil)
            _selectedPersonId = State(initialValue: task.person?.id)
        case .editBusinessTask(let task):
            _taskTitle = State(initialValue: task.title)
            _taskDescription = State(initialValue: task.taskDescription ?? "")
            _taskStatus = State(initialValue: task.taskStatus)
            _selectedBusinessId = State(initialValue: task.business?.id)
            _selectedPersonId = State(initialValue: nil)
        }
    }
    
    private var selectedBusiness: Business? {
        guard let selectedBusinessId = selectedBusinessId else {
            return nil
        }
        return allBusinesses.first { $0.id == selectedBusinessId }
    }
    
    private var selectedPerson: Person? {
        guard let selectedPersonId = selectedPersonId else {
            return nil
        }
        return allPeople.first { $0.id == selectedPersonId }
    }
    
    private var isPersonTask: Bool {
        mode.isPersonTask
    }
    
    private var isAssignmentValid: Bool {
        if isPersonTask {
            return selectedPersonId != nil
        } else {
            return selectedBusinessId != nil
        }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(
                        String(localized: "Task Title", comment: "Task title text field placeholder"),
                        text: $taskTitle
                    )
                    .autocapitalization(.sentences)
                    .focused($focusedField, equals: .title)
                    
                    TextField(
                        String(localized: "Description", comment: "Task description text field placeholder"),
                        text: $taskDescription,
                        axis: .vertical
                    )
                    .lineLimit(3...6)
                    .focused($focusedField, equals: .description)
                } header: {
                    Text(String(localized: "Task Details", comment: "Task details section header"))
                }
                
                Section {
                    Picker(
                        String(localized: "Status", comment: "Task status picker label"),
                        selection: $taskStatus
                    ) {
                        ForEach(TaskStatus.allCases, id: \.self) { status in
                            Text(status.displayName).tag(status)
                        }
                    }
                } header: {
                    Text(String(localized: "Status", comment: "Status section header"))
                }
                
                Section {
                    if isPersonTask {
                        if mode.isEditMode {
                            // Edit mode: Show read-only person assignment
                            HStack {
                                Text(String(localized: "Person", comment: "Person section label"))
                                Spacer()
                                if let selectedPerson = selectedPerson {
                                    Text(selectedPerson.fullName)
                                        .foregroundColor(.secondary)
                                }
                            }
                        } else {
                            // Add mode: Allow selection
                            NavigationLink {
                                PersonSelectionView(selectedPersonId: $selectedPersonId)
                            } label: {
                                HStack {
                                    Text(String(localized: "Person", comment: "Person section label"))
                                    Spacer()
                                    if let selectedPerson = selectedPerson {
                                        Text(selectedPerson.fullName)
                                            .foregroundColor(.secondary)
                                    } else {
                                        Text(String(localized: "Required", comment: "Required field indicator"))
                                            .foregroundColor(.red)
                                    }
                                }
                            }
                        }
                    } else {
                        if mode.isEditMode {
                            // Edit mode: Show read-only business assignment
                            HStack {
                                Text(String(localized: "Business", comment: "Business section label"))
                                Spacer()
                                if let selectedBusiness = selectedBusiness {
                                    Text(selectedBusiness.name)
                                        .foregroundColor(.secondary)
                                }
                            }
                        } else {
                            // Add mode: Allow selection
                            NavigationLink {
                                BusinessSelectionView(selectedBusinessId: $selectedBusinessId)
                            } label: {
                                HStack {
                                    Text(String(localized: "Business", comment: "Business section label"))
                                    Spacer()
                                    if let selectedBusiness = selectedBusiness {
                                        Text(selectedBusiness.name)
                                            .foregroundColor(.secondary)
                                    } else {
                                        Text(String(localized: "Required", comment: "Required field indicator"))
                                            .foregroundColor(.red)
                                    }
                                }
                            }
                        }
                    }
                } header: {
                    Text(String(localized: "Assignment", comment: "Assignment section header"))
                } footer: {
                    if mode.isEditMode {
                        Text(String(localized: "Assignment cannot be changed in edit mode", comment: "Edit mode assignment footer"))
                            .font(.caption)
                    } else if isPersonTask {
                        Text(String(localized: "A person must be selected for this task", comment: "Person task assignment footer"))
                            .font(.caption)
                    } else {
                        Text(String(localized: "A business must be selected for this task", comment: "Business task assignment footer"))
                            .font(.caption)
                    }
                }
            }
            .navigationTitle(mode.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "Cancel", comment: "Cancel button")) {
                        onCancel()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "Save", comment: "Save button")) {
                        let description = taskDescription.trimmingCharacters(in: .whitespacesAndNewlines)
                        onSave(
                            taskTitle,
                            description.isEmpty ? nil : description,
                            taskStatus,
                            selectedBusiness,
                            selectedPerson
                        )
                    }
                    .disabled(
                        taskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ||
                        !isAssignmentValid
                    )
                }
            }
            .onAppear {
                focusedField = .title
            }
        }
    }
}

#Preview("Add Person Task") {
    TaskFormSheet(
        mode: .addPersonTask,
        onSave: { _, _, _, _, _ in },
        onCancel: { }
    )
    .modelContainer(for: [Task.self, Business.self, Person.self], inMemory: true)
}

#Preview("Add Business Task") {
    TaskFormSheet(
        mode: .addBusinessTask,
        onSave: { _, _, _, _, _ in },
        onCancel: { }
    )
    .modelContainer(for: [Task.self, Business.self, Person.self], inMemory: true)
}

#Preview("Edit Person Task") {
    let person = Person(firstName: "John", lastName: "Doe")
    let task = Task(title: "Sample Task", taskDescription: "Sample description", person: person)
    return TaskFormSheet(
        mode: .editPersonTask(task),
        onSave: { _, _, _, _, _ in },
        onCancel: { }
    )
    .modelContainer(for: [Task.self, Business.self, Person.self], inMemory: true)
}

#Preview("Edit Business Task") {
    let business = Business(name: "Sample Business")
    let task = Task(title: "Sample Task", taskDescription: "Sample description", business: business)
    return TaskFormSheet(
        mode: .editBusinessTask(task),
        onSave: { _, _, _, _, _ in },
        onCancel: { }
    )
    .modelContainer(for: [Task.self, Business.self, Person.self], inMemory: true)
}
