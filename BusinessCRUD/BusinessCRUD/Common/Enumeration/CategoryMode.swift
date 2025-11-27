//
//  CategoryMode.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import Foundation

enum CategoryMode {
    case add
    case edit(Category)
    
    var title: String {
        switch self {
        case .add:
            return String(localized: "New Category", comment: "New category sheet title")
        case .edit:
            return String(localized: "Edit Category", comment: "Edit category sheet title")
        }
    }
}
