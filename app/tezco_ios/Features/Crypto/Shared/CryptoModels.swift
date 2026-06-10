//
//  CryptoModels.swift
//  tezco_ios
//
//  Shared models for Crypto feature screens.
//

import Foundation

struct DepositPinContext: Identifiable, Hashable {
    var id: String { depositId }
    let depositId: String
    let cardNumber: String
    let cardType: String
    let expirationDate: String // MMYY
    let amount: String
}

struct TransferPinContext: Identifiable, Hashable {
    var id: String { transferId }
    let transferId: String
    let cardNumber: String?
    let cardType: String?
    let expirationDate: String? // MMYY
    let amount: String
    let receiverWalletAddress: String?
}

