//
//  PersonMode.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import Foundation

enum PersonMode {
    case add
    case edit(Person)
    
    var title: String {
        switch self {
        case .add:
            return String(localized: "New Person", comment: "New person sheet title")
        case .edit:
            return String(localized: "Edit Person", comment: "Edit person sheet title")
        }
    }
}

