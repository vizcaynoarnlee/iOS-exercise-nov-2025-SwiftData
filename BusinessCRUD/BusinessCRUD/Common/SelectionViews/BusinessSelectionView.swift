//
//  BusinessSelectionView.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI
import SwiftData

struct BusinessSelectionView: View {
    @Query(sort: \Business.name, order: .forward) private var allBusinesses: [Business]
    @Binding var selectedBusinessId: UUID?
    
    var body: some View {
        List {
            Button {
                selectedBusinessId = nil
            } label: {
                HStack {
                    Text(String(localized: "None", comment: "No business selected"))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    if selectedBusinessId == nil {
                        Image(systemName: "checkmark")
                            .foregroundColor(.blue)
                    }
                }
            }
            
            ForEach(allBusinesses) { business in
                Button {
                    selectedBusinessId = business.id
                } label: {
                    HStack {
                        Text(business.name)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        if selectedBusinessId == business.id {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
        }
        .navigationTitle(String(localized: "Select Business", comment: "Business selection view title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        BusinessSelectionView(selectedBusinessId: .constant(nil))
            .modelContainer(for: Business.self, inMemory: true)
    }
}

