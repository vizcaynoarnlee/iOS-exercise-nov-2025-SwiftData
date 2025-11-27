//
//  TaskMode.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import Foundation

enum TaskMode {
    case addPersonTask
    case addBusinessTask
    case editPersonTask(Task)
    case editBusinessTask(Task)
    
    var title: String {
        switch self {
        case .addPersonTask:
            return String(localized: "New Person Task", comment: "New person task sheet title")
        case .addBusinessTask:
            return String(localized: "New Business Task", comment: "New business task sheet title")
        case .editPersonTask:
            return String(localized: "Edit Person Task", comment: "Edit person task sheet title")
        case .editBusinessTask:
            return String(localized: "Edit Business Task", comment: "Edit business task sheet title")
        }
    }
    
    var isPersonTask: Bool {
        switch self {
        case .addPersonTask, .editPersonTask:
            return true
        case .addBusinessTask, .editBusinessTask:
            return false
        }
    }
    
    var isEditMode: Bool {
        switch self {
        case .addPersonTask, .addBusinessTask:
            return false
        case .editPersonTask, .editBusinessTask:
            return true
        }
    }
    
    var task: Task? {
        switch self {
        case .addPersonTask, .addBusinessTask:
            return nil
        case .editPersonTask(let task), .editBusinessTask(let task):
            return task
        }
    }
}

