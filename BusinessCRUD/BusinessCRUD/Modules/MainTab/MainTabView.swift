//
//  MainTabView.swift
//  DownCopy
//
//  Created by Arnlee Vizcayno on 11/25/25.
//

import SwiftUI

struct MainTabView: View {
    @StateObject private var tabRouter = TabRouter()

    var body: some View {
        TabView(selection: $tabRouter.selectedIndex) {
            ForEach(tabRouter.tabs) { tab in
                Tab(tab.title, systemImage: tab.sytemImage, value: tab.id) {
                    viewForTab(tab)
                }
            }
        }
        .environmentObject(tabRouter)
    }

    func viewForTab(_ index: TabType) -> some View {
        Group {
            switch index {
            case .task:
                TaskView()
            case .contacts:
                ContactsView()
            case .tags:
                TagsView()
            case .categories:
                CategoriesView()
            }
        }
    }
}

#Preview {
    MainTabView()
}
