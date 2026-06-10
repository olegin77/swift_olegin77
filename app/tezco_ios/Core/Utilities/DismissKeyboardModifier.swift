//
//  DismissKeyboardModifier.swift
//  tezco_ios
//
//  Tap outside text fields to dismiss the keyboard.
//

import SwiftUI
import UIKit

/// Dismisses the keyboard (resign first responder).
func dismissKeyboard() {
    UIApplication.shared.sendAction(
        #selector(UIResponder.resignFirstResponder),
        to: nil,
        from: nil,
        for: nil
    )
}

extension View {
    /// Adds tap-to-dismiss keyboard: tapping on empty area dismisses the keyboard.
    /// Apply to the container that holds your text fields (e.g. the VStack inside a ScrollView).
    /// Taps on buttons or text fields still go to those controls.
    func dismissKeyboardOnTap() -> some View {
        self.contentShape(Rectangle())
            .onTapGesture {
                dismissKeyboard()
            }
    }
}
