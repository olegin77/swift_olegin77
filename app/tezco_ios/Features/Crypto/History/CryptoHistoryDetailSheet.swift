import SwiftUI

struct CryptoHistoryDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var localization = Localization.shared
    
    let item: CryptoHistoryItem
    let asset: String
    
    @State private var isLoading: Bool = true
    @State private var errorText: String? = nil
    @State private var detail: CryptoHistoryDetail? = nil
    
    var body: some View {
        VStack(spacing: 16) {
            Capsule()
                .fill(Color.black.opacity(0.12))
                .frame(width: 44, height: 5)
                .padding(.top, 8)
            
            HStack {
                Text(sheetTitle)
                    .font(.urbanist(size: 18, weight: .semibold))
                    .foregroundColor(AppColors.textPrimary)
                Spacer()
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .foregroundColor(AppColors.textSecondary)
                }
            }
            .padding(.horizontal, 16)
            
            if isLoading {
                Text("crypto.historyLoading".localized)
                    .font(.urbanist(size: 14, weight: .regular))
                    .foregroundColor(AppColors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
            } else if let errorText {
                Text(errorText)
                    .font(.urbanist(size: 14, weight: .regular))
                    .foregroundColor(AppColors.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 16)
            } else if let detail {
                VStack(alignment: .leading, spacing: 12) {
                    CryptoDetailItem(title: "crypto.id".localized, value: detail.id)
                    CryptoDetailItem(title: "crypto.amount".localized, value: "\(detail.amount) \(asset)")
                    CryptoDetailItem(title: "crypto.status".localized, value: detail.status, valueColor: detail.statusColor)
                    CryptoDetailItem(title: "crypto.createdAt".localized, value: detail.createdAt)
                    CryptoDetailItem(title: "crypto.updatedAt".localized, value: detail.updatedAt)
                }
                .padding(.horizontal, 16)
            }
            
            Spacer(minLength: 12)
        }
        .padding(.bottom, 24)
        .background(AppColors.appBackground)
        .task {
            await loadDetail()
        }
    }
    
    private var sheetTitle: String {
        if item.type == .deposit {
            return "crypto.walletTopUp".localized
        }
        return "crypto.transferDetails".localized
    }
    
    private func loadDetail() async {
        await MainActor.run {
            isLoading = true
            errorText = nil
            detail = nil
        }
        
        do {
            let d: CryptoHistoryDetail
            switch item.type {
            case .deposit:
                let resp = try await DepositService.shared.getDeposit(id: item.id)
                guard let v = resp.data else { throw APIError.noData }
                d = CryptoHistoryDetail.fromDeposit(v)
            case .payment:
                let resp = try await PaymentService.shared.getPayment(id: item.id)
                guard let v = resp.data else { throw APIError.noData }
                d = CryptoHistoryDetail.fromPayment(v)
            case .withdrawal:
                let resp = try await WithdrawalService.shared.getWithdrawal(id: item.id)
                guard let v = resp.data else { throw APIError.noData }
                d = CryptoHistoryDetail.fromWithdrawal(v)
            case .transfer:
                let resp = try await TransferService.shared.getTransfer(id: item.id)
                guard let v = resp.data else { throw APIError.noData }
                d = CryptoHistoryDetail.fromTransfer(v)
            }
            
            await MainActor.run {
                detail = d
                isLoading = false
            }
        } catch {
            await MainActor.run {
                errorText = (error as? LocalizedError)?.errorDescription ?? "error".localized
                isLoading = false
            }
        }
    }
}

struct CryptoDetailItem: View {
    let title: String
    let value: String
    var valueColor: Color = AppColors.textPrimary
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.urbanist(size: 14, weight: .medium))
                .foregroundColor(AppColors.textSecondary)
            Text(value)
                .font(.urbanist(size: 16, weight: .regular))
                .foregroundColor(valueColor)
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppColors.surface)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .strokeBorder(AppColors.border, lineWidth: 1)
                )
        }
    }
}

struct CryptoHistoryDetail {
    let id: String
    let amount: String
    let status: String
    let createdAt: String
    let updatedAt: String
    let statusColor: Color
    
    static func fromDeposit(_ v: DepositItem) -> CryptoHistoryDetail {
        CryptoHistoryDetail(
            id: v.id,
            amount: v.amount,
            status: v.status,
            createdAt: v.createdAt,
            updatedAt: v.updatedAt,
            statusColor: StatusHelper.statusColor(v.status)
        )
    }
    
    static func fromPayment(_ v: PaymentItem) -> CryptoHistoryDetail {
        CryptoHistoryDetail(
            id: v.id,
            amount: v.amount,
            status: v.status,
            createdAt: v.createdAt,
            updatedAt: v.updatedAt,
            statusColor: StatusHelper.statusColor(v.status)
        )
    }
    
    static func fromWithdrawal(_ v: WithdrawalItem) -> CryptoHistoryDetail {
        CryptoHistoryDetail(
            id: v.id,
            amount: v.amount,
            status: v.status,
            createdAt: v.createdAt,
            updatedAt: v.updatedAt,
            statusColor: StatusHelper.statusColor(v.status)
        )
    }
    
    static func fromTransfer(_ v: TransferItem) -> CryptoHistoryDetail {
        CryptoHistoryDetail(
            id: v.id,
            amount: v.amount,
            status: v.status,
            createdAt: v.createdAt,
            updatedAt: v.updatedAt,
            statusColor: StatusHelper.statusColor(v.status)
        )
    }
}

