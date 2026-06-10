//
//  AddWalletView.swift
//  tezco_ios
//
//  Add wallet form: type, name, currency. Matches app design system.
//

import SwiftUI

struct AddWalletView: View {
    @State private var walletType: String = "Internal"
    @State private var walletName: String = ""
    @State private var currency: String = "UZS"
    @State private var error: String?
    @Environment(\.dismiss) private var dismiss

    private let walletTypes = ["Internal", "External", "Builtin"]
    private let currencies = ["UZS", "USD", "EUR"]

    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Image("mycardsIcon")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 48, height: 48)
                            .foregroundColor(AppColors.Home.darkTeal)

                        Text("home.addWallet".localized)
                            .font(.urbanist(size: 20, weight: .bold))
                            .foregroundColor(AppColors.textPrimary)

                        Text("home.addWalletSubtitle".localized)
                            .font(.urbanist(size: 14, weight: .regular))
                            .foregroundColor(AppColors.textSecondary)
                    }
                    .padding(.top, 24)
                    .padding(.bottom, 8)

                    // Form in glass card
                    GlassCard {
                        VStack(alignment: .leading, spacing: 20) {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("home.walletType".localized)
                                    .font(.urbanist(size: 14, weight: .semibold))
                                    .foregroundColor(AppColors.textPrimary)

                                Picker("home.walletType".localized, selection: $walletType) {
                                    ForEach(walletTypes, id: \.self) { type in
                                        Text("home.walletType.\(type.lowercased())".localized).tag(type)
                                    }
                                }
                                .pickerStyle(.segmented)
                                .tint(AppColors.Home.darkTeal)
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("home.walletName".localized)
                                    .font(.urbanist(size: 14, weight: .semibold))
                                    .foregroundColor(AppColors.textPrimary)

                                CustomInput(
                                    text: $walletName,
                                    placeholder: "home.walletNamePlaceholder".localized,
                                    keyboardType: .default
                                )
                            }

                            VStack(alignment: .leading, spacing: 8) {
                                Text("home.currency".localized)
                                    .font(.urbanist(size: 14, weight: .semibold))
                                    .foregroundColor(AppColors.textPrimary)

                                Picker("home.currency".localized, selection: $currency) {
                                    ForEach(currencies, id: \.self) { curr in
                                        Text(curr).tag(curr)
                                    }
                                }
                                .pickerStyle(.segmented)
                                .tint(AppColors.Home.darkTeal)
                            }

                            if let error = error {
                                Text(error)
                                    .font(.urbanist(size: 13, weight: .medium))
                                    .foregroundColor(AppColors.red)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.horizontal, 16)

                    PrimaryButton(
                        buttonText: "home.addWallet".localized,
                        onPress: addWallet,
                        disabled: false,
                        loading: false
                    )
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
                .padding(.bottom, 40)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .dismissKeyboardOnTap()
        }
        .navigationBarTitleDisplayMode(.inline)
        .enableSwipeBack()
    }

    private func addWallet() {
        if walletName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            error = "home.walletNameEmpty".localized
            return
        }
        error = nil
        // Add wallet API / logic here
        dismiss()
    }
}

// MARK: - Preview

struct AddWalletView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            AddWalletView()
        }
    }
}
