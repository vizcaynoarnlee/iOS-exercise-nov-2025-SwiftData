//
//  TaskStatus.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import Foundation

enum TaskStatus: String, Codable, CaseIterable {
    case open = "open"
    case completed = "completed"
    
    var displayName: String {
        switch self {
        case .open:
            return String(localized: "Open", comment: "Task status: Open")
        case .completed:
            return String(localized: "Completed", comment: "Task status: Completed")
        }
    }
}

