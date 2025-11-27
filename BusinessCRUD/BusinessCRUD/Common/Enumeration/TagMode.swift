//
//  TabModel.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import Foundation

enum TagMode {
    case add
    case edit(Tag)
    
    var title: String {
        switch self {
        case .add:
            return String(localized: "New Tag", comment: "New tag sheet title")
        case .edit:
            return String(localized: "Edit Tag", comment: "Edit tag sheet title")
        }
    }
}
