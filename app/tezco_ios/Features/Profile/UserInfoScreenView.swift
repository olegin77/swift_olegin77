//
//  UserInfoScreenView.swift
//  tezco_ios
//
//  Displays user's personal profile information.
//

import SwiftUI

struct UserInfoScreenView: View {
    @Environment(\.dismiss) private var dismiss
    let profile: UserProfile?
    let phoneNumber: String?

    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 16) {
                        // Avatar
                        ZStack {
                            Circle()
                                .fill(AppColors.Home.darkTeal.opacity(0.12))
                                .frame(width: 80, height: 80)
                            if let first = (profile?.firstName ?? "").first {
                                Text(String(first))
                                    .font(.urbanist(size: 32, weight: .bold))
                                    .foregroundColor(AppColors.Home.darkTeal)
                            } else {
                                Image(systemName: "person.fill")
                                    .font(.system(size: 36))
                                    .foregroundColor(AppColors.Home.darkTeal)
                            }
                        }
                        .padding(.top, 8)

                        // Personal info section
                        ProfileSection(title: "userInfoScreen.personalSection".localized) {
                            VStack(spacing: 0) {
                                UserInfoRow(
                                    label: "userInfoScreen.firstName".localized,
                                    value: profile?.firstName
                                )
                                Divider().padding(.horizontal, 16)
                                UserInfoRow(
                                    label: "userInfoScreen.lastName".localized,
                                    value: profile?.lastName
                                )
                                if let middle = profile?.middleName, !middle.isEmpty {
                                    Divider().padding(.horizontal, 16)
                                    UserInfoRow(
                                        label: "userInfoScreen.middleName".localized,
                                        value: middle
                                    )
                                }
                                Divider().padding(.horizontal, 16)
                                UserInfoRow(
                                    label: "userInfoScreen.dateOfBirth".localized,
                                    value: formattedDate(profile?.dateOfBirth)
                                )
                                Divider().padding(.horizontal, 16)
                                UserInfoRow(
                                    label: "userInfoScreen.phone".localized,
                                    value: phoneNumber
                                )
                                if let email = profile?.email, !email.isEmpty {
                                    Divider().padding(.horizontal, 16)
                                    UserInfoRow(
                                        label: "userInfoScreen.email".localized,
                                        value: email
                                    )
                                }
                            }
                        }

                        // Identity section
                        if profile?.pinfl != nil || profile?.tax != nil {
                            ProfileSection(title: "userInfoScreen.identitySection".localized) {
                                VStack(spacing: 0) {
                                    if let pinfl = profile?.pinfl, !pinfl.isEmpty {
                                        UserInfoRow(
                                            label: "userInfoScreen.pinfl".localized,
                                            value: pinfl
                                        )
                                    }
                                    if let tax = profile?.tax, !tax.isEmpty {
                                        if profile?.pinfl != nil {
                                            Divider().padding(.horizontal, 16)
                                        }
                                        UserInfoRow(
                                            label: "userInfoScreen.tax".localized,
                                            value: tax
                                        )
                                    }
                                }
                            }
                        }
                    }
                    .padding(.vertical, 16)
                    .padding(.bottom, 100)
                }
                .scrollIndicators(.hidden)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
            }
        }
        .navigationTitle("userInfoScreen.title".localized)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func formattedDate(_ raw: String?) -> String? {
        guard let raw, !raw.isEmpty else { return nil }
        if let date = DateFormatterHelper.parseDate(raw) {
            let formatter = DateFormatter()
            formatter.locale = Locale.current
            formatter.dateStyle = .long
            formatter.timeStyle = .none
            return formatter.string(from: date)
        }
        return raw
    }
}

// MARK: - Info row

private struct UserInfoRow: View {
    let label: String
    let value: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.urbanist(size: 12, weight: .semibold))
                .foregroundColor(AppColors.textSecondary)
            Text(value ?? "userInfoScreen.notProvided".localized)
                .font(.urbanist(size: 15, weight: .regular))
                .foregroundColor(value != nil ? AppColors.textPrimary : AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}
