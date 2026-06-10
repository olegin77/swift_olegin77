import SwiftUI

struct CryptoHistoryScreenView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var localization = Localization.shared
    
    let asset: String
    let initialFilter: CryptoHistoryFilter
    let items: [CryptoHistoryItem]
    let onSelectItem: (CryptoHistoryItem) -> Void
    
    @State private var filter: CryptoHistoryFilter
    
    init(asset: String, initialFilter: CryptoHistoryFilter, items: [CryptoHistoryItem], onSelectItem: @escaping (CryptoHistoryItem) -> Void) {
        self.asset = asset
        self.initialFilter = initialFilter
        self.items = items
        self.onSelectItem = onSelectItem
        _filter = State(initialValue: initialFilter)
    }
    
    var body: some View {
        ZStack {
            AppColors.appBackground
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                ScrollView {
                    VStack(spacing: 12) {
                        HistoryFilterSection(
                            selectedFilter: $filter,
                            filters: CryptoHistoryFilter.allCases
                        )
                        .padding(.top, 16)
                        .padding(.horizontal, 16)
                        
                        let filtered = filteredItems
                        if filtered.isEmpty {
                            Text("crypto.historyEmpty".localized)
                                .font(.urbanist(size: 14, weight: .regular))
                                .foregroundColor(AppColors.textSecondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 16)
                                .padding(.top, 12)
                        } else {
                            ForEach(groupedHistoryItems(filtered, limit: 500), id: \.dateKey) { group in
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(group.dateLabel)
                                        .font(.urbanist(size: 14, weight: .semibold))
                                        .foregroundColor(AppColors.textPrimary)
                                        .padding(.top, 8)
                                    
                                    ForEach(group.items, id: \.id) { item in
                                        CryptoHistoryRow(item: item, asset: asset, onTap: { onSelectItem(item) })
                                    }
                                }
                                .padding(.horizontal, 16)
                                .padding(.bottom, 8)
                            }
                        }
                    }
                    .padding(.bottom, 100)
                }
                .scrollIndicators(.hidden)
            }
        }
        .navigationTitle("crypto.history".localized)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var filteredItems: [CryptoHistoryItem] {
        switch filter {
        case .all:
            return items
        case .exchanges:
            return items.filter { $0.type == .deposit || $0.type == .transfer }
        case .payments:
            return items.filter { $0.type == .payment || $0.type == .withdrawal }
        }
    }
}

