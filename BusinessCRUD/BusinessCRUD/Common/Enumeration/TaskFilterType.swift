//
//  TaskFilterType.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import Foundation

enum TaskFilterType: String, CaseIterable {
    case open
    case completed
    
    var displayName: String {
        switch self {
        case .open:
            return String(localized: "Open", comment: "Task filter: Open")
        case .completed:
            return String(localized: "Completed", comment: "Task filter: Completed")
        }
    }
}

