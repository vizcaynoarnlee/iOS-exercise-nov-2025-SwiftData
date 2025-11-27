//
//  BusinessMode.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import Foundation

enum BusinessMode {
    case add
    case edit(Business)
    
    var title: String {
        switch self {
        case .add:
            return String(localized: "New Business", comment: "New business sheet title")
        case .edit:
            return String(localized: "Edit Business", comment: "Edit business sheet title")
        }
    }
}

