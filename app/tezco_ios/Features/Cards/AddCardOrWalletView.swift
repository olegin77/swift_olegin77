//
//  AddCardOrWalletView.swift
//  tezco_ios
//
//  New design: immersive background with two glass option rows.
//

import SwiftUI

struct AddCardOrWalletView: View {
    @State private var showAddCard = false
    @State private var showAddWallet = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    // MARK: - Adaptive colours (mirrors HomeView pattern)
    private var bgColor: Color {
        colorScheme == .dark ? Color(hex: "#0E0E0E") : Color(hex: "#EFF2F5")
    }
    private var primaryText: Color {
        colorScheme == .dark ? .white : Color(hex: "#0E0E0E")
    }
    private var iconTint: Color {
        colorScheme == .dark ? .white : Color(hex: "#0E0E0E")
    }

    var body: some View {
        ZStack(alignment: .top) {
            bgColor.ignoresSafeArea()

            // Background animation bleeds behind status bar; only this layer ignores safe area.
            VStack(spacing: 0) {
                AppThemeBackground()
                    .frame(maxWidth: .infinity)
                    .frame(height: 326)
                    .clipped()
                    .clipShape(
                        UnevenRoundedRectangle(
                            topLeadingRadius: 0,
                            bottomLeadingRadius: 24,
                            bottomTrailingRadius: 24,
                            topTrailingRadius: 0
                        )
                    )
                Spacer()
            }
            .ignoresSafeArea(edges: .top)

            // Content — safe area respected automatically.
            VStack(spacing: 0) {
                Spacer().frame(height: 16)

                // Row 1 — Add Card
                optionRow(action: { showAddCard = true }) {
                    HStack(spacing: 2) {
                        Image("personSmall")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 21, height: 24)
                            .foregroundColor(iconTint)
                        Image("card")
                            .resizable()
                            .renderingMode(.template)
                            .scaledToFit()
                            .frame(width: 24, height: 24)
                            .foregroundColor(iconTint)
                    }
                    .frame(width: 47, height: 24)
                } label: {
                    Text("home.addCard".localized)
                }

                Spacer().frame(height: 16)

                // Row 2 — Add Wallet (card networks)
                optionRow(action: { showAddWallet = true }) {
                    VStack(spacing: 0) {
                        MastercardBadge()
                            .frame(width: 37, height: 20)
                        VisaBadge()
                            .frame(width: 37, height: 20)
                    }
                    .frame(width: 47, height: 40)
                } label: {
                    Text("home.addWallet".localized)
                }

                Spacer()
            }
        }
        .navigationTitle("home.addCard".localized)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAddCard) {
            AddCardDetailsView()
        }
        .sheet(isPresented: $showAddWallet) {
            AddWalletView()
        }
    }

    @ViewBuilder
    private func optionRow<Icon: View>(
        action: @escaping () -> Void,
        @ViewBuilder icon: () -> Icon,
        @ViewBuilder label: () -> Text
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 0) {
                HStack(spacing: 12) {
                    icon()
                    label()
                        .font(.urbanist(size: 16, weight: .regular))
                        .foregroundColor(primaryText)
                        .kerning(-0.32)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(primaryText)
                    .frame(width: 24, height: 24)
            }
            .padding(.leading, 24)
            .padding(.trailing, 16)
            .frame(maxWidth: .infinity)
            .frame(height: 72)
            .contentShape(Rectangle())
            .glassEffect(.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
    }
}

// MARK: - Card network badges

private struct MastercardBadge: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(Color(hex: "#EB001B"))
                .frame(width: 18, height: 18)
                .offset(x: -5)
            Circle()
                .fill(Color(hex: "#F79E1B"))
                .frame(width: 18, height: 18)
                .offset(x: 5)
            Circle()
                .fill(Color(hex: "#FF5F00"))
                .frame(width: 9, height: 18)
        }
        .clipped()
    }
}

private struct VisaBadge: View {
    var body: some View {
        Text("VISA")
            .font(.system(size: 11, weight: .black))
            .italic()
            .foregroundColor(Color(hex: "#0015FF"))
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Preview

struct AddCardOrWalletView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            NavigationStack { AddCardOrWalletView() }
                .preferredColorScheme(.light)
            NavigationStack { AddCardOrWalletView() }
                .preferredColorScheme(.dark)
        }
    }
}
