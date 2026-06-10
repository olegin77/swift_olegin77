//
//  ViewModelState.swift
//  tezco_ios
//
//  MVVM: Generic state for ViewModels (loading, loaded, error).
//

import Foundation

/// Represents the async state of a ViewModel or screen.
enum ViewModelState<Value, Failure: Error> {
    case idle
    case loading
    case loaded(Value)
    case failed(Failure)

    var isLoading: Bool {
        if case .loading = self { return true }
        return false
    }

    var value: Value? {
        if case .loaded(let v) = self { return v }
        return nil
    }

    var error: Failure? {
        if case .failed(let e) = self { return e }
        return nil
    }
}

/// Simple state for screens that only need loading/error flags (no generic value).
struct LoadingState {
    var isLoading: Bool = false
    var errorMessage: String?
    var hasError: Bool { errorMessage != nil }

    mutating func setLoading(_ loading: Bool) {
        isLoading = loading
        if loading { errorMessage = nil }
    }

    mutating func setError(_ message: String?) {
        errorMessage = message
        isLoading = false
    }

    mutating func clearError() {
        errorMessage = nil
    }
}
