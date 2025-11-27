//
//  ContactType.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import Foundation

enum ContactType: String, CaseIterable {
    case people = "People"
    case business = "Business"
    
    var displayName: String {
        switch self {
        case .people:
            return String(localized: "People", comment: "People segment title")
        case .business:
            return String(localized: "Business", comment: "Business segment title")
        }
    }
}

