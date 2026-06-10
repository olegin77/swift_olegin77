//
//  TransfersViewModel.swift
//  tezco_ios
//
//  Clean MVVM: ViewModel for Transfers screen.
//

import Foundation
import Combine

struct RecipientDisplay: Identifiable {
    let id = UUID()
    let name: String
    let phone: String
    let date: String
    let card: String?
}

enum TransferType {
    case `internal`
    case international
}

@MainActor
final class TransfersViewModel: BaseViewModel {

    @Published var searchText = ""
    @Published var recipients: [RecipientDisplay] = []
    @Published var transferType: TransferType = .internal

    override func onAppear() {
        loadRecipients()
    }

    private func loadRecipients() {
        // Placeholder; replace with TransferService/API when available
        recipients = []
    }
}
