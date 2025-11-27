//
//  TaskRowView.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI

struct TaskRowView: View {
    let task: Task
    let icon: String
    let iconColor: Color
    let onToggleStatus: (() -> Void)?
    
    @State private var visualStatus: TaskStatus
    
    init(
        task: Task,
        icon: String,
        iconColor: Color,
        onToggleStatus: (() -> Void)? = nil
    ) {
        self.task = task
        self.icon = icon
        self.iconColor = iconColor
        self.onToggleStatus = onToggleStatus
        _visualStatus = State(initialValue: task.taskStatus)
    }
    
    var body: some View {
        HStack(spacing: 12) {
            Button {
                // Optimistic UI update - animate first
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                    visualStatus = visualStatus == .open ? .completed : .open
                }
                
                // Then update the actual task after animation
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    onToggleStatus?()
                }
            } label: {
                Image(systemName: visualStatus == .completed ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(visualStatus == .completed ? .green : iconColor)
                    .font(.title3)
                    .scaleEffect(visualStatus == .completed ? 1.1 : 1.0)
            }
            .buttonStyle(.plain)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.body)
                    .foregroundColor(.primary)
                    .strikethrough(visualStatus == .completed)
                    .opacity(visualStatus == .completed ? 0.6 : 1.0)
                
                if let description = task.taskDescription, !description.isEmpty {
                    Text(description)
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                        .opacity(visualStatus == .completed ? 0.5 : 0.8)
                }
                
                if let assignedEntityName = task.assignedEntityName,
                   let assignedEntityType = task.assignedEntityType {
                    HStack(spacing: 4) {
                        Image(systemName: assignedEntityType == String(localized: "Person", comment: "Entity type: Person") ? "person.fill" : "building.fill")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(assignedEntityName)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                
                if let categories = assignedCategories, !categories.isEmpty {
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
                
                if let tags = assignedTags, !tags.isEmpty {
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
        .onChange(of: task.taskStatus) { _, newStatus in
            // Sync visual status when task status changes externally
            withAnimation {
                visualStatus = newStatus
            }
        }
    }
    
    private var assignedCategories: [Category]? {
        if let business = task.business {
            return business.categories
        }
        return nil
    }
    
    private var assignedTags: [Tag]? {
        if let person = task.person {
            return person.tags
        } else if let business = task.business {
            return business.tags
        }
        return nil
    }
}

#Preview("Person Task") {
    let tag1 = Tag(name: "Important")
    let tag2 = Tag(name: "Urgent")
    let person = Person(firstName: "John", lastName: "Doe")
    person.tags = [tag1, tag2]
    let task = Task(title: "Review proposal", taskDescription: "Review the new proposal", person: person)
    return TaskRowView(
        task: task,
        icon: "circle",
        iconColor: .blue
    )
    .padding()
}

#Preview("Business Task") {
    let category1 = Category(name: "Technology")
    let category2 = Category(name: "Enterprise")
    let tag1 = Tag(name: "Client")
    let tag2 = Tag(name: "Follow-up")
    let tag3 = Tag(name: "Priority")
    let business = Business(name: "Acme Corp")
    business.categories = [category1, category2]
    business.tags = [tag1, tag2, tag3]
    let task = Task(title: "Follow up meeting", taskDescription: "Schedule follow up", business: business)
    return TaskRowView(
        task: task,
        icon: "checkmark.circle.fill",
        iconColor: .green
    )
    .padding()
}

#Preview("Unassigned Task") {
    let task = Task(title: "General task", taskDescription: "No assignment")
    return TaskRowView(
        task: task,
        icon: "circle",
        iconColor: .blue
    )
    .padding()
}

