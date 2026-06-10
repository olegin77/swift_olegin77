//
//  ViewModelProtocol.swift
//  tezco_ios
//
//  MVVM: Common protocol for screen ViewModels.
//

import Foundation
import Combine

/// Base protocol for ViewModels. Use `@MainActor` when conforming for UI binding.
protocol ViewModelProtocol: AnyObject, ObservableObject {
    /// Optional: perform one-time setup (e.g. load initial data). Called from View's .onAppear.
    func onAppear()
}

/// Default implementation so conformers can omit onAppear when not needed.
extension ViewModelProtocol {
    func onAppear() {}
}
