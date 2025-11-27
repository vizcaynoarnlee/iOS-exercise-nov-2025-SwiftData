//
//  ErrorAlertModifier.swift
//  BusinessCRUD
//
//  Created by Arnlee Vizcayno on 11/27/25.
//

import SwiftUI

/// View modifier for displaying error alerts
struct ErrorAlertModifier: ViewModifier {
    @Binding var errorMessage: String?
    @Binding var showingError: Bool
    
    func body(content: Content) -> some View {
        content
            .alert(
                String(localized: "Error", comment: "Error alert title"),
                isPresented: $showingError
            ) {
                Button(String(localized: "OK", comment: "OK button")) {
                    errorMessage = nil
                }
            } message: {
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                }
            }
    }
}

extension View {
    /// Adds an error alert modifier to the view
    func errorAlert(
        errorMessage: Binding<String?>,
        isPresented: Binding<Bool>
    ) -> some View {
        modifier(ErrorAlertModifier(
            errorMessage: errorMessage,
            showingError: isPresented
        ))
    }
}

