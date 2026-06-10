import SwiftUI

struct HistoryCardSection: View {
    @Binding var filter: CryptoHistoryFilter
    let asset: String
    let isLoading: Bool
    let items: [CryptoHistoryItem]
    let onMore: () -> Void
    let onSelectItem: (CryptoHistoryItem) -> Void
    
    var body: some View {
        GlassCard {
            VStack(spacing: 12) {
                HStack {
                    Text("crypto.history".localized)
                        .font(.urbanist(size: 18, weight: .semibold))
                        .foregroundColor(AppColors.textPrimary)
                    
                    Spacer()
                    
                    Button(action: onMore) {
                        Text("crypto.more".localized)
                            .font(.urbanist(size: 14, weight: .regular))
                            .foregroundColor(AppColors.primaryButton)
                    }
                }
                .padding(.bottom, 4)
                
                HistoryFilterSection(
                    selectedFilter: $filter,
                    filters: CryptoHistoryFilter.allCases
                )
                
                if isLoading && items.isEmpty {
                    Text("crypto.historyLoading".localized)
                        .font(.urbanist(size: 14, weight: .regular))
                        .foregroundColor(AppColors.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 12)
                } else if items.isEmpty {
                    Text("crypto.historyEmpty".localized)
                        .font(.urbanist(size: 14, weight: .regular))
                        .foregroundColor(AppColors.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 12)
                } else {
                    ForEach(groupedHistoryItems(items, limit: 10), id: \.dateKey) { group in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(group.dateLabel)
                                .font(.urbanist(size: 14, weight: .semibold))
                                .foregroundColor(AppColors.textPrimary)
                                .padding(.top, 4)
                            
                            ForEach(group.items, id: \.id) { item in
                                CryptoHistoryRow(item: item, asset: asset, onTap: { onSelectItem(item) })
                            }
                        }
                        .padding(.bottom, 8)
                    }
                }
            }
        }
    }
}

struct CryptoHistoryRow: View {
    let item: CryptoHistoryItem
    let asset: String
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            GlassCard(level: .surface) {
                VStack(spacing: 8) {
                    HStack {
                        Text(item.operationTitle)
                            .font(.urbanist(size: 14, weight: .medium))
                            .foregroundColor(AppColors.textPrimary)
                        
                        Spacer()
                        
                        Text(StatusHelper.formatStatus(item.status))
                            .font(.urbanist(size: 14, weight: .regular))
                            .foregroundColor(StatusHelper.statusColor(item.status))
                    }
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(formatAmount(item.amount)) \(asset)")
                                .font(.urbanist(size: 16, weight: .semibold))
                                .foregroundColor(AppColors.textPrimary)
                            if let desc = item.statusDescription, !desc.isEmpty {
                                Text(desc)
                                    .font(.urbanist(size: 12, weight: .regular))
                                    .foregroundColor(AppColors.textSecondary)
                            }
                        }
                        
                        Spacer()
                        
                        Text(DateFormatterHelper.timeFormatter.string(from: item.createdAt))
                            .font(.urbanist(size: 14, weight: .regular))
                            .foregroundColor(AppColors.textSecondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .buttonStyle(.plain)
    }
    
    private func formatAmount(_ raw: String) -> String {
        guard let v = Double(raw) else { return raw }
        let formatter = NumberFormatter()
        formatter.locale = Locale.current
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 6
        return formatter.string(from: NSNumber(value: v)) ?? raw
    }
}

