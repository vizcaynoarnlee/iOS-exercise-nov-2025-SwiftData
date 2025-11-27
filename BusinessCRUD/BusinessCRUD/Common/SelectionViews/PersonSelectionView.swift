//
//  PersonSelectionView.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI
import SwiftData

struct PersonSelectionView: View {
    @Query(sort: \Person.lastName, order: .forward) private var allPeople: [Person]
    @Binding var selectedPersonId: UUID?
    
    var body: some View {
        List {
            Button {
                selectedPersonId = nil
            } label: {
                HStack {
                    Text(String(localized: "None", comment: "No person selected"))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    if selectedPersonId == nil {
                        Image(systemName: "checkmark")
                            .foregroundColor(.blue)
                    }
                }
            }
            
            ForEach(allPeople) { person in
                Button {
                    selectedPersonId = person.id
                } label: {
                    HStack {
                        Text(person.fullName)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        if selectedPersonId == person.id {
                            Image(systemName: "checkmark")
                            .foregroundColor(.blue)
                        }
                    }
                }
            }
        }
        .navigationTitle(String(localized: "Select Person", comment: "Person selection view title"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        PersonSelectionView(selectedPersonId: .constant(nil))
            .modelContainer(for: Person.self, inMemory: true)
    }
}

