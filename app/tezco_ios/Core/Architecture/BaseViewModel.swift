//
//  BaseViewModel.swift
//  tezco_ios
//
//  MVVM: Base class for ViewModels with common loading/error handling.
//

import Foundation
import Combine

/// Base ViewModel with shared loading and error state. Subclass or use as reference for new screens.
@MainActor
class BaseViewModel: ObservableObject, ViewModelProtocol {

    @Published var loadingState = LoadingState()
    @Published var isRefreshing = false

    init() {}

    /// Override in subclasses for one-time setup (e.g. load initial data). Called from View's .onAppear.
    func onAppear() {}

    var isLoading: Bool {
        get { loadingState.isLoading }
        set { loadingState.setLoading(newValue) }
    }

    var errorMessage: String? {
        get { loadingState.errorMessage }
        set { loadingState.errorMessage = newValue }
    }

    var hasError: Bool {
        loadingState.hasError
    }

    /// Override in subclasses to load data. Base runs on MainActor.
    func load() async {}

    /// Call from View's .refreshable { await viewModel.refresh() } or viewModel.refreshData().
    func refresh() async {
        isRefreshing = true
        await load()
        isRefreshing = false
    }

    func clearError() {
        loadingState.clearError()
    }

    /// Run an async load with automatic loading/error state. Use in subclass load().
    func runWithState<T>(block: () async throws -> T) async -> T? {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            let result = try await block()
            return result
        } catch APIError.accountNotActivated {
            return nil
        } catch {
            errorMessage = error.localizedDescription
            TelegramErrorTracker.shared.track(error, context: String(describing: type(of: self)))
            return nil
        }
    }
}
