//
//  TabType.swift
//  DownCopy
//
//  Created by Arnlee Vizcayno on 11/25/25.
//

import Foundation

enum TabType: Int, Identifiable {
    case task = 0
    case contacts
    case tags
    case categories

    var id: Int {
        rawValue
    }

    var title: String {
        switch self {
        case .task:
            return "task"
        case .contacts:
            return "contacts"
        case .tags:
            return "tags"
        case .categories:
            return "categories"
        }
    }

    var sytemImage: String {
        switch self {
        case .task:
            return "square.stack"
        case .contacts:
            return "book.closed.fill"
        case .tags:
            return "tag"
        case .categories:
            return "folder"
        }
    }
}
